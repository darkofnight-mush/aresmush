module AresMUSH
  module Chronicles

    class Stats

      # ------------------------------------------------------------
      # LOAD YAML
      # ------------------------------------------------------------
      # CONFIGURATION ACCESS
      #
      # All YAML loading is delegated to Loader, which owns
      # configuration caching and file access.
      #
      # DESIGN DECISIONS:
      #
      # - Maintain one authoritative configuration loader.
      # - Preserve these public methods for compatibility with
      #   existing commands, character sheets, and dice rolls.
      # - Keep configuration loading separate from stat resolution
      #   and validation.
      #
      # Administrators should modify the corresponding YAML files
      # rather than these methods when customizing game rules.
      # ------------------------------------------------------------

      def self.attributes
        Loader.stats[:attributes]
      end

      def self.skills
        Loader.stats[:skills]
      end

      def self.traits
        Loader.stats[:traits]
      end

      def self.derived
        Loader.stats[:derived]
      end

      # ------------------------------------------------------------
      # SPLAT HELPERS
      # ------------------------------------------------------------
      def self.get_splat(char)
        return nil if !char
        cc = ChroniclesChar.for_char(char)
        data = cc.chronicles || {}
        data["splat"]
      end

      def self.splat_groups(char)
        splat = get_splat(char)
        return [] if !splat

        data = Loader.splat(splat, "stats")
        return [] if !data

        data.values
      end

      # ------------------------------------------------------------
      # STAT DEFINITION REGISTRATION
      #
      # PURPOSE:
      #
      # Provides a shared registration mechanism for both core and
      # game-line-specific character statistics.
      #
      # The configuration loader determines which files to read.
      # This registry determines how their definitions are combined.
      #
      # DESIGN DECISIONS:
      #
      # - All ordinary numeric stat definitions use the same
      #   registration rules, regardless of their game line.
      #
      # - File-level metadata supplies shared defaults.
      #   Individual definitions may override those defaults.
      #
      # - Kind identifies the mechanical type of a statistic,
      #   such as attribute, skill, arcanum, or discipline.
      #
      # - Category identifies the organizational grouping,
      #   such as physical, mental, social, or arcana.
      #
      # - A base_cap is an ordinary permanent rating limit,
      #   not an absolute ceiling on effective ratings.
      #
      # - Duplicate canonical names raise an error rather than
      #   silently replacing an existing definition.
      #
      # - Registration does not assign character ratings,
      #   calculate modifiers, or enforce advancement rules.
      #
      # CONFIGURATION EXAMPLE:
      #
      #   metadata:
      #     kind: arcanum
      #     default: 0
      #     min: 0
      #     base_cap: 5
      #
      #   arcana:
      #     death:
      #       abbrev: dea
      #       description: "Power over death and decay."
      #
      # Death inherits the shared metadata automatically.
      # A setting placed directly under death overrides the
      # corresponding shared setting.
      #
      # ADMINISTRATOR GUIDE:
      #
      # Add or modify definitions in the appropriate YAML files.
      # New game-line statistics do not require new Ruby code.
      #
      # Canonical stat names must be unique among the definitions
      # available to a particular character.
      #
      # The same name may exist in two independent game lines,
      # provided those definitions are never combined.
      #
      # ------------------------------------------------------------

      def self.register_group(combined, group, origin:, kind: nil)
        return unless group.is_a?(Hash)

        metadata = group["metadata"] || {}

        group.each do |category, stats|
          next if category == "metadata"
          next unless stats.is_a?(Hash)

          stats.each do |name, data|
            next unless data.is_a?(Hash)

            key = name.to_s.downcase

            if combined.key?(key)
              raise ArgumentError,
                "Duplicate stat definition: #{key} (#{origin})"
            end

            # Core categories supply a fixed mechanical kind.
            # Game-line definitions declare their kind in YAML.

            definition = metadata.merge(data)
            definition["category"] = category
            definition["kind"] = kind || definition["kind"]

            unless definition["kind"].is_a?(String) &&
                   !definition["kind"].strip.empty?
              raise ArgumentError,
                "Missing stat kind: #{key} (#{origin})"
            end

            combined[key] = definition
          end
        end
      end

      # ------------------------------------------------------------
      # CORE STAT REGISTRY
      #
      # Core definitions are shared by every character.
      # Cache the combined definitions to avoid rebuilding them
      # for every stat lookup.
      # ------------------------------------------------------------

      def self.all_stats
        @all_stats ||= begin
          combined = {}

          sources = {
            "attribute" => attributes,
            "skill" => skills,
            "trait" => traits,
            "derived" => derived
          }

          sources.each do |kind, group|
            register_group(
              combined,
              group,
              origin: "core/#{kind}",
              kind: kind
            )
          end

          combined
        end
      end

      # ------------------------------------------------------------
      # CHARACTER-AWARE STAT REGISTRY
      #
      # Begin with a copy of the core registry and add definitions
      # from the character's own game line.
      #
      # Mortals and characters whose game lines are unavailable
      # receive only the core definitions through this method.
      #
      # Copying the registry prevents supernatural definitions
      # from leaking into the shared core registry or into
      # characters belonging to other game lines.
      #
      # Stored character data is not modified here.
      # ------------------------------------------------------------

      # ------------------------------------------------------------
      # STAT REPLACEMENT
      #
      # PURPOSE:
      #
      # Allows supernatural game lines to substitute their own
      # mechanical traits for existing core traits.
      #
      # CONFIGURATION EXAMPLE:
      #
      #   supernatural:
      #     wisdom:
      #       kind: morality
      #       replaces: integrity
      #       default: 7
      #       min: 0
      #       base_cap: 10
      #
      # A Mage would have Wisdom instead of Integrity in their
      # active stat registry.
      #
      # DESIGN DECISIONS:
      #
      # - Replacements are applied after all definitions have been
      #   registered. Configuration file order does not matter.
      #
      # - Only existing core traits may currently be replaced.
      #   This prevents circular or chained replacements.
      #
      # - A trait cannot replace itself.
      #
      # - Two traits cannot replace the same core trait.
      #
      # - Invalid replacements raise descriptive configuration
      #   errors instead of silently removing definitions.
      #
      # - Replacement affects active mechanical definitions only.
      #   Stored character ratings are never deleted or transferred.
      #
      # - Character transformations and rating conversion belong
      #   to separate systems.
      #
      # ADMINISTRATOR GUIDE:
      #
      # Use replaces when a supernatural trait genuinely takes
      # the mechanical place of a shared trait.
      #
      # Do not use replaces merely to rename or hide a statistic.
      #
      # Removing the replacement definition restores the original
      # core trait to the active registry.
      #
      # MODIFY WITH CAUTION:
      #
      # Replacing a trait referenced by a formula may require an
      # appropriate replacement formula. This method does not
      # automatically rewrite formulas or prerequisites.
      # ------------------------------------------------------------

      def self.apply_replacements(combined)
        replacements = {}

        combined.each do |key, definition|
          next unless definition.key?("replaces")

          target = definition["replaces"]

          unless target.is_a?(String) && !target.strip.empty?
            raise ArgumentError,
              "Invalid replacement target for #{key}"
          end

          target = target.strip.downcase

          if key == target
            raise ArgumentError,
              "Stat cannot replace itself: #{key}"
          end

          if all_stats.key?(key)
            raise ArgumentError,
              "Core stat cannot declare a replacement: #{key}"
          end

          unless all_stats.key?(target) && combined.key?(target)
            raise ArgumentError,
              "Invalid replacement: #{key} cannot replace #{target}; target must be a core stat"
          end

          if replacements.key?(target)
            raise ArgumentError,
              "Conflicting replacements for #{target}: #{replacements[target]} and #{key}"
          end

          replacements[target] = key
        end

        # Apply replacements only after every declaration has
        # been validated successfully.

        replacements.each_key do |target|
          combined.delete(target)
        end

        combined
      end

      # ------------------------------------------------------------

      def self.all_stats_for(char)
        combined = all_stats.dup

        splat_groups(char).each do |group|
          register_group(
            combined,
            group,
            origin: "game-line statistics"
          )
        end

        apply_replacements(combined)
      end

      # ------------------------------------------------------------
      # RESOLVE NAME (SAFE + UX FRIENDLY)
      # ------------------------------------------------------------
      # Resolve a statistic using deterministic matching precedence.
      #
      # MATCHING ORDER:
      #
      # 1. Exact canonical statistic name.
      # 2. Exact configured abbreviation.
      # 3. Unique partial name of at least three characters.
      #
      # An exact match must not become ambiguous merely because
      # another statistic begins with the same characters.
      #
      # Spaces are normalized to underscores so multiword names
      # such as "Animal Ken" resolve to their canonical keys.
      #
      # Explicit abbreviations may be shorter than three characters.
      # The minimum length applies only to inferred partial matches.
      #
      # Character-specific definitions are used when a character
      # is supplied, preserving supernatural template restrictions.
      #
      # RETURN VALUES:
      #
      #   { stat: "strength" }
      #   { error: :no_input }
      #   { error: :invalid_type }
      #   { error: :not_found }
      #   { error: :ambiguous, matches: [...] }

      def self.resolve_stat(name, char = nil)
        return { error: :no_input } if name.nil?
        return { error: :invalid_type } unless name.is_a?(String)

        key = name.downcase.strip.gsub(/\s+/, "_")

        return { error: :no_input } if key.empty?

        stats = char ? all_stats_for(char) : all_stats

        # Exact canonical names always take precedence.

        return { stat: key } if stats.key?(key)

        # Configured abbreviations take precedence over prefixes.
        # Duplicate abbreviations remain explicitly ambiguous.

        matches = stats.select do |stat, data|
          stat.is_a?(String) &&
            data["abbrev"]&.downcase == key
        end.keys

        return { stat: matches.first } if matches.size == 1

        if matches.size > 1
          return { error: :ambiguous, matches: matches.sort }
        end

        # Partial matching is a convenience, not an alternative
        # to an explicitly configured name or abbreviation.

        return { error: :not_found } if key.length < 3

        matches = stats.keys.select do |stat|
          stat.is_a?(String) && stat.start_with?(key)
        end

        return { stat: matches.first } if matches.size == 1
        return { error: :not_found } if matches.empty?

        { error: :ambiguous, matches: matches.sort }
      end

      # ------------------------------------------------------------
      # GET STAT DATA
      # ------------------------------------------------------------
      def self.get_stat(name, char = nil)
        result = resolve_stat(name, char)
        return nil if result[:error]

        key = result[:stat]
        stats = char ? all_stats_for(char) : all_stats
        stats[key]
      end

      # ------------------------------------------------------------
      # CHARACTER STAT RESOLUTION
      #
      # PURPOSE:
      #
      # Connects character data and mechanical definitions to the
      # independent StatResolver calculation engine.
      #
      # DESIGN DECISIONS:
      #
      # - Preserve Stats.get as the standard interface for gameplay.
      #   Existing dice rolls and character sheets should not need
      #   to implement their own calculation logic.
      #
      # - Stored, base, and effective ratings remain separate.
      #   Advancement should normally evaluate base ratings rather
      #   than ratings increased by temporary supernatural effects.
      #
      # - Modifiers do not overwrite permanent character ratings.
      #
      # - Permanent rating caps are enforced by assignment and
      #   advancement systems, not by stat retrieval.
      #
      # - A new resolver is created when requested so calculations
      #   reflect the character's current ratings and modifiers.
      #
      # - Unknown stat names return zero through Stats.get and
      #   Stats.get_base for compatibility with existing commands.
      #
      # EXTENSION POINT:
      #
      # The future modifier service will collect applicable effects
      # from Merits, powers, forms, equipment, and Conditions.
      #
      # INTENTIONAL OMISSIONS:
      #
      # This interface does not award advancement currency, spend
      # resources, enforce prerequisites, or assign permanent stats.
      # ------------------------------------------------------------

      def self.resolver_for(char, modifiers: [])
        cc = ChroniclesChar.for_char(char)
        data = cc.chronicles || {}

        persistent_modifiers = data["modifiers"] || []

        StatResolver.new(
          all_stats_for(char),
          data,
          modifiers: persistent_modifiers + modifiers
        )
      end

      # Returns the explicitly stored rating.
      # Unassigned statistics return nil rather than their default.

      def self.get_stored(char, stat_name)
        return nil unless char

        result = resolve_stat(stat_name, char)
        return nil if result[:error]

        resolver_for(char).stored(result[:stat])
      end

      # Returns the permanent, unmodified rating.
      # Defaults and derived formulas are included.

      def self.get_base(char, stat_name)
        return nil unless char

        result = resolve_stat(stat_name, char)
        return 0 if result[:error]

        resolver_for(char).base(result[:stat])
      end

      # Returns the effective rating used during gameplay.
      #
      # Optional contextual modifiers may be supplied for a
      # particular calculation without storing them permanently.
      #
      # Example:
      #
      #   Stats.get(char, "defense", modifiers: [
      #     {
      #       "source" => "temporary_penalty",
      #       "stat" => "defense",
      #       "operation" => "add",
      #       "value" => -2
      #     }
      #   ])

      def self.get(char, stat_name, modifiers: [])
        return nil unless char

        result = resolve_stat(stat_name, char)
        return 0 if result[:error]

        resolver_for(
          char,
          modifiers: modifiers
        ).effective(result[:stat])
      end

      # ------------------------------------------------------------
      # FORMULA EVALUATION
      #
      # Formula evaluation is handled by models/stat_resolver.rb.
      #
      # DESIGN DECISION:
      #
      # Maintain a single calculation engine so that character
      # sheets, dice rolls, combat, and advancement consistently
      # resolve statistics using the same mechanical rules.
      #
      # Do not introduce separate formula evaluators here.
      # Use get_base or get for calculated character ratings.
      # ------------------------------------------------------------

      # ------------------------------------------------------------
      # GROUPED OUTPUT
      # ------------------------------------------------------------
      def self.grouped
        {
          attributes: attributes.reject { |k, _| k == "metadata" },
          skills: skills.reject { |k, _| k == "metadata" },
          derived: derived.reject { |k, _| k == "metadata" }
        }
      end

      # ------------------------------------------------------------
      # SPECIALTIES
      # ------------------------------------------------------------

      # Normalize specialty input (handles spaces, casing)
      def self.normalize_specialty(name)
        return nil if !name
        name.to_s.downcase.strip.gsub(/\s+/, "_")
      end

      def self.specialties_for(char, stat)
        cc = ChroniclesChar.for_char(char)
        data = cc.chronicles || {}

        specs = data["specialties"] || {}
        stat_specs = specs[stat.to_s] || {}

        stat_specs.keys
      end

      def self.specialty_active?(char, stat, name)
        cc = ChroniclesChar.for_char(char)
        data = cc.chronicles || {}

        specs = data["specialties"] || {}
        stat_specs = specs[stat.to_s] || {}

        stat_specs[name.to_s].to_i > 0
      end

      # Resolve specialty like stats (prefix matching, ambiguity safe)
      def self.resolve_specialty(char, stat, input)
        return nil if !char || !stat || !input

        input = normalize_specialty(input)

        specs = specialties_for(char, stat)

        matches = specs.select do |s|
          s == input || s.start_with?(input)
        end

        return matches.first if matches.size == 1
        return nil if matches.empty?

        { error: :ambiguous, matches: matches }
      end

      # Add or remove a specialty using the shared persistence interface.
      #
      # Specialty normalization and mechanical rules belong here.
      # Character record retrieval and saving belong to ChroniclesChar.
      #
      # Existing behavior is preserved:
      #
      # - Positive values activate a specialty.
      # - Zero or negative values remove a specialty.
      # - Empty specialty groups are removed.
      #
      # Stricter assignment rules and advancement requirements will
      # be introduced through the mechanical validation system.

      def self.set_specialty(char, stat, name, value)
        name = normalize_specialty(name)

        ChroniclesChar.mutate(char) do |data|
          data["specialties"] ||= {}
          data["specialties"][stat] ||= {}

          if value.to_i > 0
            data["specialties"][stat][name] = 1
          else
            data["specialties"][stat].delete(name)
            data["specialties"].delete(stat) if data["specialties"][stat].empty?
          end
        end
      end

    end
  end
end