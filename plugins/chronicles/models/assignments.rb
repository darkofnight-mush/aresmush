module AresMUSH
  module Chronicles

    # ============================================================
    # MECHANICAL ASSIGNMENT VALIDATION
    # ============================================================
    #
    # PURPOSE:
    #
    # Validates proposed permanent statistic assignments and
    # administrative overrides using mechanical configuration.
    #
    # ORDINARY ASSIGNMENTS:
    #
    # - Must target an assignable statistic.
    # - Must satisfy the configured minimum and base cap.
    #
    # ADMINISTRATIVE OVERRIDES:
    #
    # - May bypass ordinary assignment eligibility.
    # - May bypass ordinary minimum and maximum ratings.
    # - Must still satisfy absolute rating constraints.
    #
    # ABSOLUTE CONSTRAINTS:
    #
    # absolute_min:
    #   Defaults to zero when not explicitly configured.
    #
    # absolute_max:
    #   No absolute ceiling unless explicitly configured.
    #
    # These constraints describe valid stored ratings, not
    # effective ratings produced through mechanical modifiers.
    #
    # SPECIALTIES:
    #
    # - Must belong to a statistic supporting specialties.
    # - Accept only zero (remove) or one (add).
    #
    # RESPONSIBILITY:
    #
    # This class performs mechanical validation only.
    # It does not access the database or change character data.
    #
    # Character authorization and chargen restrictions belong
    # to the command handlers.
    #
    # The meaning of administrative authority is determined by
    # the native Ares permission system.
    #
    # ============================================================

    class Assignments

      # Returns a player-readable error or nil if the proposed
      # rating is mechanically valid.

      def self.rating_error(stat_name, definition, value, override: false)
        name = display_name(stat_name)

        unless definition.is_a?(Hash)
          return "Stat not found: #{name}."
        end

        unless value.is_a?(Integer)
          return "#{name} must be assigned a whole number."
        end

        absolute_min = definition.fetch("absolute_min", 0)
        absolute_max = definition["absolute_max"]

        if value < absolute_min
          return "#{name} cannot be lower than #{absolute_min}."
        end

        if absolute_max && value > absolute_max
          return "#{name} cannot exceed #{absolute_max}."
        end

        # Administrative overrides bypass ordinary assignment
        # restrictions but never absolute validity constraints.

        return nil if override

        if definition["assignable"] == false || definition["formula"]
          return "#{name} cannot be assigned directly. " \
                 "Staff may establish an administrative override."
        end

        minimum = definition["min"]
        maximum = definition["base_cap"]

        if minimum && value < minimum
          return "#{name} has a normal minimum rating of #{minimum}."
        end

        if maximum && value > maximum
          return "#{name} has a normal maximum rating of #{maximum}."
        end

        nil
      end

      # Specialties are binary associations, not ordinary
      # numeric statistic ratings.

      def self.specialty_error(stat_name, definition, value)
        name = display_name(stat_name)

        unless definition.is_a?(Hash)
          return "Stat not found: #{name}."
        end

        unless definition["specialties"] == true
          return "#{name} does not support specialties."
        end

        unless value.is_a?(Integer) && [0, 1].include?(value)
          return "Specialty assignments require 1 to add or 0 to remove."
        end

        nil
      end

      def self.display_name(stat_name)
        stat_name.to_s.split("_").map(&:capitalize).join(" ")
      end

      private_class_method :display_name

    end
  end
end
