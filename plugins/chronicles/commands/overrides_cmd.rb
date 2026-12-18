module AresMUSH
  module Chronicles

    # ============================================================
    # ADMINISTRATIVE OVERRIDE COMMANDS
    # ============================================================
    #
    # INSPECTION:
    #
    #   sheet/overrides
    #   sheet/overrides Deviant
    #
    # SELECTIVE REMOVAL:
    #
    #   sheet/clear Strength
    #   sheet/clear Deviant/Strength
    #
    # PERMISSIONS:
    #
    # - Players may inspect their own overrides.
    # - Staff may inspect other characters through view_sheets
    #   or manage_abilities.
    # - Clearing any override requires manage_abilities.
    #
    # DESIGN DECISIONS:
    #
    # - Display the underlying normal base rating.
    # - Display the active administrative override.
    # - Preserve other overrides during selective removal.
    # - Permit inspection and clearing of obsolete overrides.
    # - Preserve administrator attribution and timestamps.
    # - Do not provide a bulk-clear operation.
    # - Use native Ares targeting and command execution.
    #
    # ============================================================

    class OverridesCmd
      include CommandHandler
      include CommandSupport
      include DisplayFormatting

      WIDTH = 78

      def parse_args
        @parse_error = nil
        @target_name = nil
        @stat_name = nil

        raw = cmd.args.to_s.strip

        if cmd.switch_is?("overrides")
          @target_name = raw unless raw.empty?

        elsif cmd.switch_is?("clear")

          if raw.empty?
            @parse_error = "Usage: sheet/clear [character/]<stat>"
            return
          end

          parts = raw.split("/", -1).map(&:strip)

          if parts.size > 2 || parts.any?(&:empty?)
            @parse_error = "Usage: sheet/clear [character/]<stat>"
            return
          end

          @target_name = parts.first if parts.size == 2
          @stat_name = parts.last

        else
          @parse_error = "Unknown override management switch."
        end
      end

      # A clearing operation always requires staff authorization,
      # even when performed on the actor's own character.

      def check_override_command
        return @parse_error if @parse_error

        if cmd.switch_is?("clear") && !can_manage_abilities?
          return t("dispatcher.not_allowed")
        end

        nil
      end

      def handle
        if @target_name
          ClassTargetFinder.with_a_character(
            @target_name, client, enactor
          ) do |model|
            process_target(model)
          end
        else
          process_target(enactor)
        end
      end

      private

      def can_manage_abilities?
        enactor && enactor.has_permission?("manage_abilities")
      end

      def can_view?(model)
        enactor && model && (
          model.id == enactor.id ||
          can_manage_abilities? ||
          enactor.has_permission?("view_sheets")
        )
      end

      def process_target(model)
        unless model
          client.emit_failure("A character is required.")
          return
        end

        if cmd.switch_is?("clear")

          unless can_manage_abilities?
            client.emit_failure(t("dispatcher.not_allowed"))
            return
          end

          clear_override(model)

        else

          unless can_view?(model)
            client.emit_failure(t("dispatcher.not_allowed"))
            return
          end

          show_overrides(model)
        end

      rescue ArgumentError => error
        client.emit_failure(error.message)
      end

      # ------------------------------------------------------------
      # OVERRIDE INSPECTION
      #
      # Normal base previews the result of clearing this particular
      # override while retaining all other active overrides.
      #
      # Obsolete overrides are displayed even when the corresponding
      # stat is no longer available to the character's template.
      # ------------------------------------------------------------

      def show_overrides(model)
        records = Overrides.list(model)

        client.emit(
          themed_heading("ADMINISTRATIVE OVERRIDES: #{model.name}")
        )

        client.emit("")

        if records.empty?
          client.emit("No active administrative overrides.")
          client.emit("")
          client.emit(themed_footer)
          return
        end

        definitions = Stats.character_definitions(model)
        resolver = Stats.resolver_for(model)

        format_string = "%-38s %18s %20s"

        client.emit(
          format(
            format_string,
            "Statistic",
            "Normal Rating",
            "Override"
          )
        )

        client.emit(themed_divider)

        records.sort_by { |key, record| key }.each do |key, record|

          name = Stats.display_name(key)

          if definitions.key?(key)
            normal = resolver.normal_base(key)
          else
            normal = "--"
          end

          name_lines = wrap_display_label(name, 38)

          client.emit(
            format(
              format_string,
              name_lines.shift,
              normal,
              record["value"]
            )
          )

          name_lines.each do |continuation|

            client.emit(
              format(
                format_string,
                continuation,
                "",
                ""
              )
            )

          end

          actor = record["actor_name"] || "Unknown"
          timestamp = record["timestamp"] || "Unknown"

          client.emit("  Applied by: #{actor}")
          client.emit("  Applied at: #{timestamp}")

          unless definitions.key?(key)
            client.emit("  Statistic unavailable to current template.")
          end

          client.emit("")
        end

        client.emit(themed_footer)
      end

      # ------------------------------------------------------------
      # SELECTIVE OVERRIDE REMOVAL
      #
      # Clearing an override never changes stored base ratings,
      # other administrative overrides, or mechanical modifiers.
      # ------------------------------------------------------------

      def clear_override(model)
        removed = Overrides.clear(model, @stat_name)

        client.emit_success(
          "Cleared administrative override on " \
          "#{model.name}/#{@stat_name} (#{removed['value']})."
        )
      end

    end
  end
end
