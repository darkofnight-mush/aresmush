require 'time'

module AresMUSH
  module Chronicles

    # ============================================================
    # CHARACTER MODIFIER MANAGEMENT
    # ============================================================
    #
    # PURPOSE:
    #
    # Stores and manages persistent bonuses and penalties applied
    # to character statistics.
    #
    # This is a general-purpose bookkeeping system, not an
    # automated supernatural ability or spellcasting system.
    #
    # EXAMPLE RECORD:
    #
    #   {
    #     "id" => 1,
    #     "stat" => "strength",
    #     "operation" => "add",
    #     "value" => 2,
    #     "reason" => "Honing the Form (Life 2)"
    #   }
    #
    # DESIGN DECISIONS:
    #
    # - Every manually assigned modifier requires a reason.
    #
    # - Positive values increase a rating.
    #   Negative values decrease a rating.
    #
    # - Multiple modifiers may affect the same statistic.
    #   Their effects are cumulative.
    #
    # - Each modifier has a character-specific numeric identifier.
    #   This allows individual modifiers to be removed independently.
    #
    # - Identifiers are not reused after removal.
    #
    # - Modifiers remain active until explicitly removed.
    #
    # - Modifiers never overwrite permanent character ratings.
    #
    # - Derived-stat recalculation belongs to StatResolver.
    #
    # - Command permissions belong to the command handlers.
    #
    # ADMINISTRATOR GUIDE:
    #
    # A modifier may represent a spell, Merit, injury, equipment
    # effect, house rule, or any other mechanical adjustment.
    #
    # The reason is descriptive text. The modifier system does
    # not attempt to interpret or enforce the referenced rule.
    #
    # INTENTIONAL OMISSIONS:
    #
    # No expiration timers, spell registries, automatic stacking
    # restrictions, or supernatural ability automation.
    #
    # ============================================================

    class Modifiers

      # Returns copies of the character's modifier records.
      #
      # Listing modifiers does not change their stored values.

      def self.list(char)
        cc = ChroniclesChar.for_char(char)
        data = cc.chronicles || {}

        (data["modifiers"] || []).map(&:dup)
      end

      # MODIFIER HISTORY
      #
      # Active modifiers and historical records serve different
      # purposes.
      #
      # modifiers:
      #   Contains only currently active mechanical adjustments.
      #   StatResolver reads this collection.
      #
      # modifier_log:
      #   Contains historical additions and removals.
      #   Historical records do not affect mechanical ratings.
      #
      # DESIGN DECISIONS:
      #
      # - Removing a modifier does not erase its history.
      #
      # - Each successful change creates a new historical entry.
      #
      # - Historical records retain the original modifier ID,
      #   statistic, value, and reason.
      #
      # - Actor IDs identify who performed the change.
      #   Actor names preserve the name used at the time.
      #
      # - Timestamps are stored in UTC using ISO 8601.
      #
      # - The active records and history are saved together.
      #
      # - There is no ordinary command for deleting history.
      #
      # ADMINISTRATOR GUIDE:
      #
      # Correct an incorrect modifier by removing it and applying
      # a new modifier. Both actions remain in the history.
      #
      # This is an administrative audit trail, not a tamper-proof
      # ledger. Direct database access can alter stored records.

      def self.history(char)
        cc = ChroniclesChar.for_char(char)
        data = cc.chronicles || {}

        (data["modifier_log"] || []).map(&:dup)
      end

      # Adds a historical event to the pending character update.
      #
      # This helper does not independently save character data.
      # The caller saves the active modifiers and history together.

      def self.append_log(data, action, record, actor:, reason: nil)
        unless actor && actor.respond_to?(:id) && actor.respond_to?(:name)
          raise ArgumentError, "Modifier actor required."
        end

        history = (data["modifier_log"] || []).map(&:dup)

        entry = {
          "action" => action,
          "id" => record["id"],
          "stat" => record["stat"],
          "operation" => record["operation"],
          "value" => record["value"],
          "reason" => record["reason"],
          "actor_id" => actor.id.to_s,
          "actor_name" => actor.name.to_s,
          "timestamp" => Time.now.utc.iso8601
        }

        removal_reason = reason.to_s.strip

        if action == "remove" && !removal_reason.empty?
          entry["removal_reason"] = removal_reason
        end

        history << entry

        data["modifier_log"] = history
      end

      private_class_method :append_log

      # Adds a modifier to an active character statistic.
      #
      # Stat names are resolved through the same registry used
      # by character sheets, stat lookup, and dice rolls.
      #
      # Invalid input raises ArgumentError with an explanation
      # suitable for presentation by the command handler.

      def self.add(char, stat_name, amount, reason, actor:)
        raise ArgumentError, "Character required." unless char

        result = Stats.resolve_stat(stat_name, char)

        if result[:error] == :ambiguous
          raise ArgumentError,
            "Ambiguous stat: #{result[:matches].join(', ')}"
        end

        if result[:error]
          raise ArgumentError, "Stat not found: #{stat_name}"
        end

        # Require a signed or unsigned whole number.
        # Do not silently convert malformed input into zero.

        unless /\A[+-]?\d+\z/.match?(amount.to_s.strip)
          raise ArgumentError, "Modifier must be a whole number."
        end

        value = Integer(amount.to_s.strip, 10)

        if value.zero?
          raise ArgumentError, "Modifier cannot be zero."
        end

        reason = reason.to_s.strip

        if reason.empty?
          raise ArgumentError, "A modifier reason is required."
        end

        ChroniclesChar.mutate(char) do |data|
          records = data["modifiers"] || []
          history = data["modifier_log"] || []

          # Allocate an identifier using the saved sequence, active
          # modifiers, and historical records.
          #
          # Historical IDs must be considered because removed
          # modifiers no longer appear in the active collection.
          #
          # This protects against identifier reuse if the sequence
          # is missing or outdated after manual editing or import.

          highest_active_id = records.map do |record|
            record["id"].to_i
          end.max || 0

          highest_historical_id = history.map do |entry|
            entry["id"].to_i
          end.max || 0

          next_id = [
            data["modifier_sequence"].to_i,
            highest_active_id,
            highest_historical_id
          ].max + 1

          record = {
            "id" => next_id,
            "stat" => result[:stat],
            "operation" => "add",
            "value" => value,
            "reason" => reason
          }

          records << record

          data["modifiers"] = records
          data["modifier_sequence"] = next_id

          append_log(data, "add", record, actor: actor)

          # Return the applied modifier after the shared persistence
          # interface successfully saves the complete character data.

          record.dup
        end
      end

      # Removes one modifier by its numeric identifier.
      #
      # The modifier sequence is deliberately preserved.
      # Removing a modifier must not change permanent ratings
      # or other modifiers affecting the same statistic.

      def self.remove(char, identifier, actor:, reason: nil)
        raise ArgumentError, "Character required." unless char

        unless /\A[1-9]\d*\z/.match?(identifier.to_s.strip)
          raise ArgumentError, "Invalid modifier ID."
        end

        id = identifier.to_i

        ChroniclesChar.mutate(char) do |data|
          records = data["modifiers"] || []

          index = records.index do |record|
            record["id"] == id
          end

          unless index
            raise ArgumentError, "Modifier ##{id} not found."
          end

          removed = records.delete_at(index)

          data["modifiers"] = records

          # Record the removal in the same pending character update.
          # The original modifier information remains in history.
          #
          # Do not reset or decrement the modifier sequence.
          # Previously issued identifiers must never be reused.

          append_log(
            data,
            "remove",
            removed,
            actor: actor,
            reason: reason
          )

          # Return the removed modifier after persistence succeeds.

          removed
        end
      end

    end
  end
end
