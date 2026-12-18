module AresMUSH
  module Chronicles

    # ============================================================
    # CHARACTER STATISTIC ASSIGNMENTS
    # ============================================================
    #
    # PRIMARY COMMANDS:
    #
    #   sheet/set Strength=3
    #   sheet/set Brawl.Boxing=1
    #   sheet/set Deviant/Strength=3
    #   sheet/override Deviant/Strength=7
    #
    # COMPATIBILITY COMMANDS:
    #
    #   set Strength=3
    #   set Brawl.Boxing=1
    #   set Deviant/Strength=3
    #   set/force Deviant/Strength=7
    #
    # DESIGN DECISIONS:
    #
    # - Preserve native Ares command execution and permissions.
    # - Resolve targeted characters using ClassTargetFinder.
    # - Resolve statistics against the target's game-line template.
    # - Validate mechanical assignments before persistence.
    # - Ordinary assignments respect chargen restrictions.
    # - Staff may bypass chargen restrictions.
    # - Administrative overrides require explicit authorization.
    # - Administrative overrides preserve underlying base data.
    # - All mechanical writes use the shared persistence interface.
    #
    # ============================================================

    class SetCmd
      include CommandHandler
      include CommandSupport

      attr_accessor :stat_name, :value

      # ------------------------------------------------------------
      # ARGUMENT PARSING
      #
      # Parse structure only. Character-dependent validation occurs
      # after the target character has been resolved.
      # ------------------------------------------------------------

      def parse_args
        @parse_error = nil
        @target_name = nil
        @base_stat = nil
        @specialty = nil
        @override = false

        self.stat_name = nil
        self.value = nil

        case cmd.root
        when "set"
          if cmd.switch_is?("force")
            @override = true
          elsif !cmd.switch.to_s.empty?
            @parse_error = "Unknown set switch: #{cmd.switch}"
            return
          end
        when "sheet"
          if cmd.switch_is?("override")
            @override = true
          elsif !cmd.switch_is?("set")
            @parse_error = "Unknown sheet assignment switch."
            return
          end
        else
          @parse_error = "Unknown assignment command."
          return
        end

        raw = cmd.args.to_s.strip

        if raw.empty?
          @parse_error = "Usage: sheet/set [character/]<stat>=<value>"
          return
        end

        name, val = raw.split("=", 2)
        name = name.to_s.strip

        # An optional character name precedes the statistic.

        target_parts = name.split("/", -1).map(&:strip)

        if target_parts.size > 2
          @parse_error = "Use only one character separator."
          return
        end

        if target_parts.size == 2
          @target_name = target_parts.first

          if @target_name.empty?
            @parse_error = "A character name is required."
            return
          end
        end

        self.stat_name = target_parts.last.to_s

        if stat_name.empty?
          @parse_error = "A statistic name is required."
          return
        end

        if val.nil? || val.strip.empty?
          @parse_error = "A rating value is required."
          return
        end

        unless /\A[+-]?\d+\z/.match?(val.strip)
          @parse_error = "Rating must be a whole number."
          return
        end

        self.value = Integer(val.strip, 10)

        parts = stat_name.split(".", -1).map(&:strip)

        if parts.size > 2
          @parse_error = "Use only one specialty separator."
          return
        end

        if parts.first.to_s.empty?
          @parse_error = "A statistic name is required."
          return
        end

        if parts.size == 2 && parts.last.empty?
          @parse_error = "A specialty name is required after the period."
          return
        end

        @base_stat = parts.first
        @specialty = parts[1]

        if @override && @specialty
          @parse_error = "Administrative overrides cannot be applied to specialties."
        end
      end

      # ------------------------------------------------------------
      # NATIVE COMMAND VALIDATION
      #
      # Permission to override must be checked even when the actor
      # is editing their own character.
      # ------------------------------------------------------------

      def check_assignment
        return @parse_error if @parse_error

        if @override && !can_manage_abilities?
          return t("dispatcher.not_allowed")
        end

        nil
      end

      # ------------------------------------------------------------
      # TARGET RESOLUTION
      # ------------------------------------------------------------

      def handle
        if @target_name
          ClassTargetFinder.with_a_character(
            @target_name, client, enactor
          ) do |model|
            assign_to(model)
          end
        else
          assign_to(enactor)
        end
      end

      private

      def can_manage_abilities?
        enactor && enactor.has_permission?("manage_abilities")
      end

      # ------------------------------------------------------------
      # AUTHORIZATION AND MECHANICAL VALIDATION
      #
      # Validate against the target's actual stat definitions.
      # No assignment is persisted until authorization and
      # mechanical validation have both succeeded.
      # ------------------------------------------------------------

      def assign_to(model)
        unless model && enactor
          client.emit_failure("A character is required.")
          return
        end

        staff = can_manage_abilities?

        if model.id != enactor.id && !staff
          client.emit_failure(t("dispatcher.not_allowed"))
          return
        end

        unless staff
          error = Chargen.check_chargen_locked(model)

          if error
            client.emit_failure(error)
            return
          end
        end

        result = Stats.resolve_stat(@base_stat, model)

        if result[:error] == :ambiguous
          client.emit_failure(
            "Ambiguous stat: #{@base_stat} could mean #{result[:matches].join(', ')}"
          )
          return
        end

        if result[:error]
          error = Stats.subtype_error_message(result, @base_stat)
          client.emit_failure(error || "Stat not found: #{@base_stat}")
          return
        end

        key = result[:stat]

        definition = Stats.get_stat(key, model)

        error = if @specialty
          Assignments.specialty_error(key, definition, value)
        else
          Assignments.rating_error(
            key, definition, value, override: @override
          )
        end

        if error
          client.emit_failure(error)
          return
        end

        if @specialty
          assign_specialty(model, key)
        elsif @override
          apply_override(model, key)
        else
          assign_rating(model, key, definition)
        end
      rescue ArgumentError => error
        client.emit_failure(error.message)
      end

      # ------------------------------------------------------------
      # PERSISTENCE
      # ------------------------------------------------------------

      def assign_specialty(model, key)
        Stats.set_specialty(model, key, @specialty, value)

        display = Stats.normalize_specialty(@specialty)

        if value == 1
          client.emit_success(
            "Added specialty #{display} to #{model.name}/#{key}."
          )
        else
          client.emit_success(
            "Removed specialty #{display} from #{model.name}/#{key}."
          )
        end
      end

      def apply_override(model, key)
        Overrides.apply(model, key, value, actor: enactor)

        client.emit_success(
          "Administrative override: #{model.name}/#{key} = #{value}."
        )
      end

      def assign_rating(model, key, definition)

        # Avoid changing an underlying rating while an override
        # conceals that rating from the ordinary character sheet.

        ChroniclesChar.mutate(model) do |data|
          active = data["admin_overrides"] || {}

          if active.key?(key)
            raise ArgumentError,
              "#{key} has an active administrative override. Clear it before assigning a base rating."
          end

          removable = definition["default"] == 0 && (
            definition["kind"] == "merit" ||
            definition["subtype_name"]
          )

          if removable && value.zero?
            data.delete(key)
          else
            data[key] = value
          end
        end

        if model.id == enactor.id
          client.emit_success("Set #{key} to #{value}.")
        else
          client.emit_success(
            "Set #{model.name}/#{key} to #{value}."
          )
        end
      end

    end
  end
end
