module AresMUSH
  module Chronicles

    # ============================================================
    # STAT RESOLVER
    # ============================================================
    #
    # PURPOSE:
    #
    # Calculates character statistics using their definitions,
    # stored ratings, defaults, formulas, and active modifiers.
    #
    # RATING TYPES:
    #
    # Stored:
    #   The explicitly assigned value in the character database.
    #   Returns nil when no value has been assigned.
    #
    # Base:
    #   The stored rating, configured default, or derived formula
    #   calculated using unmodified component statistics.
    #
    # Effective:
    #   The rating after applying applicable modifiers. Derived
    #   statistics use effective component ratings.
    #
    # DESIGN DECISIONS:
    #
    # - Resolution is read-only. Calculating a statistic must never
    #   change the character's permanently stored ratings.
    #
    # - Explicit zero ratings are preserved rather than replaced
    #   with configured defaults.
    #
    # - Derived statistics inherit modifications to their component
    #   statistics. Increasing Size therefore also increases Health.
    #
    # - Modifiers may affect derived statistics directly.
    #
    # - Permanent rating caps belong to character generation and
    #   advancement validation. This resolver does not enforce them.
    #
    # - Effective ratings may exceed permanent rating caps through
    #   supernatural abilities, Merits, and other effects.
    #
    # - The resolver is independent of Ares character objects and
    #   database storage, allowing it to be tested independently.
    #
    # - Calculated values are cached for the lifetime of a resolver
    #   instance. Create a new instance when ratings or modifiers
    #   change.
    #
    # INTENTIONAL OMISSIONS:
    #
    # - This class does not determine which modifiers are active.
    #   That responsibility belongs to the modifier system.
    #
    # - It does not enforce advancement costs, prerequisites,
    #   supernatural power caps, or character generation rules.
    #
    # - It does not track expendable resources or advancement
    #   currency balances.
    #
    # ============================================================

    class StatResolver

      def initialize(definitions, data, modifiers: [])
        @definitions = definitions
        @data = data || {}
        @modifiers = modifiers
        @cache = {}
      end

      # ------------------------------------------------------------
      # PUBLIC INTERFACE
      #
      # These methods expect canonical stat names, such as
      # "dexterity" rather than "Dex".
      #
      # Name and abbreviation resolution belongs to Stats.
      # ------------------------------------------------------------

      def stored(key)
        @data[key]
      end

      # ADMINISTRATIVE BASE OVERRIDES
      #
      # Overrides replace ordinary base ratings or formulas without
      # changing the underlying stored character statistics.
      #
      # Clearing an override restores ordinary resolution.
      # Applicable mechanical modifiers continue to affect the
      # overridden rating.
      #
      # Zero is a valid override.
      #
      # Authorization and mechanical validation belong to the
      # assignment system rather than the resolver.

      def administrative_override(key)
        records = @data["admin_overrides"] || {}
        record = records[key]

        return nil unless record

        Integer(record.fetch("value"))
      end

      # NORMAL BASE INSPECTION
      #
      # Calculates a statistic's base rating as though its own
      # administrative override had been removed.
      #
      # Other administrative overrides remain in effect.
      #
      # This is a read-only preview of selective override removal.
      # It must not change character data or the current resolver's
      # cached calculations.
      #
      # Used by administrative override inspection and character
      # sheet presentation.

      def normal_base(key)
        records = @data["admin_overrides"] || {}

        return base(key) unless records.key?(key)

        remaining = records.reject do |name, record|
          name == key
        end

        ordinary_data = @data.merge(
          "admin_overrides" => remaining
        )

        self.class.new(@definitions, ordinary_data).base(key)
      end

      def base(key)
        resolve(key, :base, [])
      end

      def effective(key)
        resolve(key, :effective, [])
      end

      # ------------------------------------------------------------
      # MODIFIER BREAKDOWN
      # ------------------------------------------------------------
      #
      # Explains the difference between a statistic's base and
      # effective ratings.
      #
      # Used by dice roll output and future mechanical inspection
      # commands.
      #
      # EXAMPLES:
      #
      # A +2 Strength modifier contributes:
      #
      #   +2 to Strength
      #   +2 to Speed
      #
      # A +1 Size modifier contributes:
      #
      #   +1 to Size
      #   +1 to Health
      #
      # A Dexterity modifier may contribute nothing to Defense
      # when Wits remains the lower component Attribute.
      #
      # DESIGN DECISIONS:
      #
      # - Reuse the existing resolver and formula engine.
      #
      # - Apply modifiers progressively in their stored order.
      #
      # - Measure the actual change in the requested statistic
      #   after each modifier is introduced.
      #
      # - Exclude modifiers that contribute no change.
      #
      # - Preserve the original modifier reason and identifier.
      #
      # - Contributions must sum to effective minus base.
      #
      # - Do not modify character data or active modifiers.
      #
      # ORDERING:
      #
      # For nonlinear formulas, individual contributions may
      # depend on the order in which modifiers are applied.
      # Their combined contribution remains accurate.
      #
      # These contributions explain the resulting rating.
      # They are not additional modifiers to apply again.
      #
      # PERFORMANCE:
      #
      # This method performs additional calculations for display.
      # Ordinary base and effective rating lookups do not incur
      # this additional work.
      #
      # EXTENSION POINT:
      #
      # Future modifier operations automatically participate
      # through the existing resolver implementation.
      #
      # ------------------------------------------------------------

      def modifier_breakdown(key)
        previous = base(key)
        applied = []
        contributions = []

        @modifiers.each do |modifier|
          applied << modifier

          resolver = self.class.new(
            @definitions,
            @data,
            modifiers: applied.dup
          )

          current = resolver.effective(key)
          difference = current - previous

          unless difference.zero?
            contributions << {
              "id" => modifier["id"],
              "stat" => modifier["stat"],
              "target_stat" => key,
              "value" => difference,
              "original_value" => modifier["value"],
              "reason" => modifier["reason"]
            }
          end

          previous = current
        end

        contributions
      end

      private

      # ------------------------------------------------------------
      # RESOLVE A STATISTIC
      #
      # Determines the unmodified value before applying any
      # modifiers relevant to the requested resolution mode.
      #
      # The dependency trail detects circular formulas and prevents
      # infinite recursion caused by configuration errors.
      # ------------------------------------------------------------

      def resolve(key, mode, trail)
        if trail.include?(key)
          raise ArgumentError,
            "Circular stat formula: #{(trail + [key]).join(' -> ')}"
        end

        definition = @definitions.fetch(key)
        cache_key = [key, mode]

        return @cache[cache_key] if @cache.key?(cache_key)

        # An explicit administrative override takes precedence over
        # ordinary permanent ratings, defaults, and formulas.
        # Effective modifiers are still applied below.

        override = administrative_override(key)

        if !override.nil?
          value = override
        elsif definition["formula"]
          value = evaluate_formula(
            definition["formula"],
            mode,
            trail + [key]
          )
        else
          raw = stored(key)

          value = if raw.nil?
            definition.fetch("default", 0).to_i
          else
            raw.to_i
          end
        end

        if mode == :effective
          value = apply_modifiers(key, value)
        end

        @cache[cache_key] = value
      end

      # ------------------------------------------------------------
      # APPLY MODIFIERS
      #
      # Example modifier:
      #
      # {
      #   "source" => "merit:giant",
      #   "stat" => "size",
      #   "operation" => "add",
      #   "value" => 1
      # }
      #
      # Positive values provide bonuses.
      # Negative values provide penalties.
      #
      # The source identifies where a modifier originated and will
      # support future stat breakdowns and administrative tools.
      #
      # EXTENSION POINT:
      #
      # Additional operations, such as replacement, multiplication,
      # and alternative formulas, may be introduced here.
      #
      # Unsupported operations raise an error instead of silently
      # producing incorrect character ratings.
      # ------------------------------------------------------------

      def apply_modifiers(key, value)
        @modifiers.each do |modifier|
          next unless modifier.fetch("stat") == key

          case modifier.fetch("operation")
          when "add"
            value += Integer(modifier.fetch("value"))
          else
            raise ArgumentError,
              "Unsupported modifier operation: " \
              "#{modifier['operation']}"
          end
        end

        value
      end

      # ------------------------------------------------------------
      # EVALUATE A DERIVED STAT FORMULA
      #
      # Supported expressions:
      #
      #   stamina + size
      #   strength + dexterity + 5
      #   min(dexterity, wits) + athletics
      #
      # Component statistics are resolved using the requested mode.
      # Base formulas use base values; effective formulas use
      # effective values.
      #
      # SAFETY:
      #
      # Formulas are parsed as a restricted expression language.
      # They are never executed as arbitrary Ruby code.
      #
      # Administrators may customize formulas in YAML using the
      # supported syntax.
      # ------------------------------------------------------------

      def evaluate_formula(formula, mode, trail)
        terms = formula.split("+", -1).map(&:strip)

        if terms.empty? || terms.any?(&:empty?)
          raise ArgumentError, "Invalid stat formula: #{formula}"
        end

        terms.sum do |term|
          minimum = /\Amin\(\s*([^,()]+)\s*,\s*([^,()]+)\s*\)\z/i.match(term)

          if minimum
            [
              evaluate_term(minimum[1], mode, trail),
              evaluate_term(minimum[2], mode, trail)
            ].min
          else
            evaluate_term(term, mode, trail)
          end
        end
      end

      # ------------------------------------------------------------
      # EVALUATE AN INDIVIDUAL FORMULA TERM
      #
      # A term may be an integer or the canonical name of another
      # statistic.
      #
      # Unknown statistics and malformed expressions raise errors
      # rather than silently returning zero.
      # ------------------------------------------------------------

      def evaluate_term(term, mode, trail)
        term = term.strip.downcase

        return Integer(term, 10) if /\A-?\d+\z/.match?(term)

        unless /\A[a-z][a-z0-9_]*\z/.match?(term)
          raise ArgumentError, "Invalid formula term: #{term}"
        end

        resolve(term, mode, trail)
      end

    end
  end
end
