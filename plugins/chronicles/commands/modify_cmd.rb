module AresMUSH
  module Chronicles

    # ============================================================
    # MODIFIER MANAGEMENT COMMAND
    # ============================================================
    #
    # SUPPORTED SYNTAX:
    #
    #   modify Deviant/Strength=+2/Honing the Form (Life 2)
    #   modify Deviant/Defense=-2/Injury
    #   modify/remove Deviant=1
    #   modify/remove Deviant=1/Spell ended
    #
    # PURPOSE:
    #
    # Provides player and staff access to persistent temporary
    # stat modifiers.
    #
    # RESPONSIBILITIES:
    #
    # - Parse command arguments.
    # - Resolve the target through native Ares character matching.
    # - Enforce permissions.
    # - Delegate mechanical changes to the Modifiers model.
    # - Report successful operations and validation errors.
    #
    # AUTHORIZATION:
    #
    # Players may manage their own modifiers.
    # Managing another character requires manage_abilities.
    #
    # Authorization is checked against the resolved character,
    # not the name supplied in the command.
    #
    # DESIGN DECISIONS:
    #
    # - Modifier validation belongs to the Modifiers model.
    # - Mechanical calculations belong to StatResolver.
    # - All successful changes are historically logged.
    # - Reasons may contain spaces and additional slashes.
    # - Removing a modifier does not delete its history.
    #
    # SAFE TO MODIFY:
    #
    # Usage messages and success message formatting.
    #
    # Do not bypass the authorization check or write directly
    # to character modifier records from this command.
    #
    # ============================================================

    class ModifyCmd

      include CommandHandler
      include CommandSupport

      attr_accessor :target, :stat_name, :amount,
                    :modifier_id, :reason

      def parse_args
        left, right = cmd.args.to_s.split("=", 2)

        if removing?
          self.target = left.to_s.strip

          id, explanation = right.to_s.split("/", 2)

          self.modifier_id = id.to_s.strip
          self.reason = explanation.to_s.strip
        else
          name, stat = left.to_s.split("/", 2)
          value, explanation = right.to_s.split("/", 2)

          self.target = name.to_s.strip
          self.stat_name = stat.to_s.strip
          self.amount = value.to_s.strip
          self.reason = explanation.to_s.strip
        end
      end

      # Validate command structure before resolving a character.
      #
      # The model remains responsible for validating actual stat
      # names, numeric adjustments, and modifier identifiers.

      def check_syntax
        valid = if cmd.root == "sheet"
          cmd.switch_is?("modify") || cmd.switch_is?("unmodify")
        else
          cmd.root == "modify" &&
            (cmd.switch.nil? || cmd.switch_is?("remove"))
        end

        return "Unknown modifier command: #{cmd.root_plus_switch}" unless valid

        if removing?
          if target.empty? || modifier_id.empty?
            return "Usage: #{cmd.root_plus_switch} <character>=<id>[/reason]"
          end
        else
          if target.empty? || stat_name.empty? ||
             amount.empty? || reason.empty?

            return "Usage: #{cmd.root_plus_switch} <character>/<stat>=<amount>/<reason>"
          end
        end

        nil
      end

      def check_actor
        return nil if enactor

        "You must be logged in to manage modifiers."
      end

      def handle
        ClassTargetFinder.with_a_character(
          target, client, enactor
        ) do |model|

          unless authorized?(model)
            client.emit_failure t('dispatcher.not_allowed')
            next
          end

          begin
            if removing?
              remove_modifier(model)
            else
              add_modifier(model)
            end
          rescue ArgumentError => error
            client.emit_failure error.message
          end
        end
      end

      private

      # Both command forms invoke the same removal operation.
      def removing?
        if cmd.root == "sheet"
          cmd.switch_is?("unmodify")
        else
          cmd.switch_is?("remove")
        end
      end

      # Check ownership using stable character identifiers.
      #
      # The native Ares permission system handles staff roles
      # and automatically authorizes administrators.

      def authorized?(model)
        enactor && (
          model.id == enactor.id ||
          enactor.has_permission?("manage_abilities")
        )
      end

      def add_modifier(model)
        record = Modifiers.add(
          model,
          stat_name,
          amount,
          reason,
          actor: enactor
        )

        client.emit_success(
          "Applied modifier ##{record['id']} to " \
          "#{model.name}: #{describe_modifier(record)}."
        )
      end

      def remove_modifier(model)
        record = Modifiers.remove(
          model,
          modifier_id,
          actor: enactor,
          reason: reason
        )

        client.emit_success(
          "Removed modifier ##{record['id']} from " \
          "#{model.name}: #{describe_modifier(record)}."
        )
      end

      # Presentation only. Does not alter stored stat names
      # or modifier values.

      def describe_modifier(record)
        stat = record["stat"].split("_").map(&:capitalize).join(" ")
        adjustment = format("%+d", record["value"])

        "#{stat} #{adjustment} (#{record['reason']})"
      end

    end
  end
end
