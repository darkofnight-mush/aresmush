require "time"

module AresMUSH
  module Chronicles

    # ============================================================
    # ADMINISTRATIVE STATISTIC OVERRIDES
    # ============================================================
    #
    # PURPOSE:
    #
    # Stores explicit administrative exceptions to ordinary
    # character statistic resolution.
    #
    # An override replaces a statistic's normal base rating
    # without destroying its stored rating, default, or formula.
    #
    # EXAMPLE:
    #
    #   "admin_overrides" => {
    #     "strength" => {
    #       "value" => 7,
    #       "actor_id" => "42",
    #       "actor_name" => "Deviant",
    #       "timestamp" => "2026-12-16T19:30:00Z"
    #     }
    #   }
    #
    # DESIGN DECISIONS:
    #
    # - Maintain one active override per statistic.
    # - Preserve the original permanent character data.
    # - Replacing an override does not change the underlying stat.
    # - Clearing an override restores ordinary resolution.
    # - Other overrides remain unaffected by selective removal.
    # - Active modifiers continue to apply to overridden ratings.
    # - Use the shared ChroniclesChar persistence interface.
    # - Preserve administrator attribution and timestamps.
    #
    # RESPONSIBILITY:
    #
    # This model manages override persistence.
    # StatResolver interprets the stored overrides.
    #
    # Mechanical rating constraints belong to the assignment
    # validation system. Administrative authorization belongs
    # to the command handlers.
    #
    # This model does not automatically enforce permissions,
    # advancement costs, or game-line-specific rating limits.
    #
    # ============================================================

    class Overrides

      # Returns active overrides indexed by canonical stat name.
      #
      # Copies prevent callers from changing returned records
      # accidentally.

      def self.list(char)
        raise ArgumentError, "Character required." unless char

        record = ChroniclesChar.for_char(char)
        data = record.chronicles || {}

        (data["admin_overrides"] || {}).transform_values(&:dup)
      end

      # Establishes or replaces an administrative override.
      #
      # The caller must perform mechanical validation and
      # authorization before invoking this method.

      def self.apply(char, stat_name, value, actor:)
        raise ArgumentError, "Character required." unless char

        unless actor && actor.respond_to?(:id) && actor.respond_to?(:name)
          raise ArgumentError, "Override actor required."
        end

        unless value.is_a?(Integer)
          raise ArgumentError, "Override rating must be a whole number."
        end

        result = Stats.resolve_stat(stat_name, char)

        if result[:error] == :ambiguous
          raise ArgumentError,
            "Ambiguous stat: #{result[:matches].join(', ')}"
        end

        if result[:error]
          raise ArgumentError, "Stat not found: #{stat_name}"
        end

        key = result[:stat]

        ChroniclesChar.mutate(char) do |data|
          records = data["admin_overrides"] || {}

          override = {
            "value" => value,
            "actor_id" => actor.id.to_s,
            "actor_name" => actor.name.to_s,
            "timestamp" => Time.now.utc.iso8601
          }

          records[key] = override

          data["admin_overrides"] = records

          override.dup
        end
      end

      # Removes one administrative override.
      #
      # A canonical stored name is accepted even if the statistic
      # is no longer available to the character's current template.
      # This allows staff to clear obsolete overrides after changes
      # to character templates or game-line configuration.
      #
      # No operation is provided for clearing every override
      # simultaneously.

      def self.clear(char, stat_name)
        raise ArgumentError, "Character required." unless char

        unless stat_name.is_a?(String) && !stat_name.strip.empty?
          raise ArgumentError, "Statistic name required."
        end

        key = stat_name.downcase.strip.gsub(/\s+/, "_")

        result = Stats.resolve_stat(stat_name, char)

        ChroniclesChar.mutate(char) do |data|
          records = data["admin_overrides"] || {}

          unless records.key?(key)
            if result[:error] == :ambiguous
              raise ArgumentError,
                "Ambiguous stat: #{result[:matches].join(', ')}"
            end

            key = result[:stat] unless result[:error]
          end

          unless records.key?(key)
            raise ArgumentError,
              "No administrative override exists for #{stat_name}."
          end

          removed = records.delete(key)

          if records.empty?
            data.delete("admin_overrides")
          else
            data["admin_overrides"] = records
          end

          removed.dup
        end
      end
    end
  end
end
