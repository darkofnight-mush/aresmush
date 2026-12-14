require "yaml"

module AresMUSH
  module Chronicles

    # ============================================================
    # CONFIGURATION LOADER
    # ============================================================
    #
    # PURPOSE:
    #
    # Loads mechanical definitions from the Chronicles YAML files.
    # Provides a shared configuration interface for other parts
    # of the plugin.
    #
    # DESIGN DECISIONS:
    #
    # - Game mechanics should be configurable through YAML wherever
    #   practical, without requiring administrators to modify Ruby.
    #
    # - The loader reads definitions but does not interpret them,
    #   enforce rules, calculate ratings, or modify characters.
    #
    # - Configuration is cached in memory to avoid repeatedly
    #   reading the same files during normal gameplay.
    #
    # - Supernatural templates have independent directories,
    #   allowing additional splats to be introduced without
    #   rewriting the core configuration loader.
    #
    # CONFIGURATION DIRECTORY:
    #
    # config/
    #   stats/       Core attributes, skills, and other traits
    #   merits/      Shared Merit definitions
    #   powers/      Shared supernatural power definitions
    #   splats/      Supernatural template-specific definitions
    #
    # SAFE TO MODIFY:
    #
    # Administrators should ordinarily edit the YAML files rather
    # than this Ruby file.
    #
    # MODIFY WITH CAUTION:
    #
    # Changes to the structure returned by these methods may affect
    # character sheets, dice rolls, validation, and other systems.
    #
    # ============================================================

    class Loader

      # ------------------------------------------------------------
      # LOAD A SINGLE YAML FILE
      #
      # Paths are relative to the Chronicles config directory.
      #
      # Example:
      #   Loader.load_yaml("stats/attributes.yml")
      #
      # Missing files return an empty hash. Invalid YAML raises
      # an error so configuration problems are not silently hidden.
      # ------------------------------------------------------------

      def self.load_yaml(path)
        full_path = File.join(Chronicles.plugin_dir, "config", path)

        return {} unless File.exist?(full_path)

        YAML.load_file(full_path)
      end

      # ------------------------------------------------------------
      # LOAD A DIRECTORY
      #
      # Loads all .yml files directly inside the specified directory.
      # Subdirectories are intentionally not searched recursively.
      #
      # Each filename becomes a key in the returned hash.
      #
      # Example:
      #
      #   splats/mage/arcana.yml
      #   splats/mage/paths.yml
      #   splats/mage/mage_merits.yml
      #
      # Returns:
      #
      #   {
      #     "arcana" => {...},
      #     "paths" => {...},
      #     "mage_merits" => {...}
      #   }
      # ------------------------------------------------------------

      def self.load_dir(dir)
        base = File.join(Chronicles.plugin_dir, "config", dir)

        return {} unless Dir.exist?(base)

        Dir[File.join(base, "*.yml")].each_with_object({}) do |file, hash|
          key = File.basename(file, ".yml")
          hash[key] = YAML.load_file(file)
        end
      end

      # ------------------------------------------------------------
      # CORE STAT DEFINITIONS
      #
      # Attributes:
      #   Fundamental physical, mental, and social capabilities.
      #
      # Skills:
      #   Learned abilities and their specialty configuration.
      #
      # Traits:
      #   Stored secondary statistics, such as Size and Integrity.
      #
      # Derived:
      #   Statistics calculated from other traits, such as Health,
      #   Defense, Speed, Initiative, and maximum Willpower.
      #
      # These definitions describe the available statistics.
      # They do not contain individual character ratings.
      #
      # Stat caps, defaults, formulas, and modifiers are interpreted
      # by the stat and progression systems, not by this loader.
      # ------------------------------------------------------------

      def self.stats
        @stats ||= {
          attributes: load_yaml("stats/attributes.yml"),
          skills: load_yaml("stats/skills.yml"),
          traits: load_yaml("stats/traits.yml"),
          derived: load_yaml("stats/derived.yml")
        }
      end

      # ------------------------------------------------------------
      # SHARED MERIT DEFINITIONS
      #
      # Loads Merit configuration from config/merits/.
      #
      # Eligibility, prerequisites, costs, and mechanical effects
      # will be handled by the Merit and advancement systems.
      # ------------------------------------------------------------

      def self.merits
        @merits ||= load_dir("merits")
      end

      # ------------------------------------------------------------
      # SHARED POWER DEFINITIONS
      #
      # Reserved for powers that are not specific to one splat.
      # The directory may be absent if no shared powers are defined.
      # ------------------------------------------------------------

      def self.powers
        @powers ||= load_dir("powers")
      end

      # ------------------------------------------------------------
      # GAME-LINE CONFIGURATION
      #
      # PURPOSE:
      #
      # Loads configuration belonging to an individual game line,
      # such as Mage, Vampire, Werewolf, or Changeling.
      #
      # DESIGN DECISIONS:
      #
      # - Each game line is an independent, optional module.
      #
      # - Administrators may disable a game line in template.yml
      #   or remove its entire configuration directory.
      #
      # - Missing or disabled game lines return no active
      #   definitions rather than preventing the core system
      #   from operating.
      #
      # - Configuration is separated by mechanical purpose.
      #   Numeric stats, identity selections, Merits, resources,
      #   and powers are loaded independently.
      #
      # - Disabling a game line does not delete character data.
      #   This loader never modifies the character database.
      #
      # ADMINISTRATOR GUIDE:
      #
      # To add a game line, create a directory under config/splats/
      # and provide a template.yml file with enabled: true.
      #
      # Place additional YAML files in the appropriate directories:
      #
      #   stats/       Numeric character ratings
      #   identity/    Character identity selections
      #   merits/      Game-line-specific Merits
      #   resources/   Expendable resource definitions
      #   powers/      Supernatural abilities
      #
      # Multiple YAML files may be placed in each directory.
      # Administrators may organize these files as desired.
      #
      # EXAMPLES:
      #
      #   Loader.template("mage")
      #   Loader.enabled?("mage")
      #   Loader.splat("mage", "stats")
      #   Loader.splat("mage", "merits")
      #
      # ============================================================

      # Loads the central game-line configuration.
      # Missing templates return an empty hash.

      def self.template(name)
        key = name.to_s.strip.downcase

        return {} unless valid_directory_name?(key)

        @templates ||= {}
        @templates[key] ||= load_yaml(
          File.join("splats", key, "template.yml")
        ) || {}
      end

      # A game line must explicitly be enabled in template.yml.
      # Missing templates are considered disabled.

      def self.enabled?(name)
        template(name)["enabled"] == true
      end

      # Loads configuration from a specific game-line category.
      #
      # The default category is stats for compatibility with the
      # existing character-aware stat registry.

      def self.splat(name, category = "stats")
        key = name.to_s.strip.downcase
        category = category.to_s.strip.downcase

        return {} unless valid_directory_name?(key)
        return {} unless valid_directory_name?(category)
        return {} unless enabled?(key)

        @splats ||= {}
        @splats[key] ||= {}

        @splats[key][category] ||= load_dir(
          File.join("splats", key, category)
        )
      end

      # Directory identifiers may contain letters, numbers,
      # underscores, and hyphens.
      #
      # This prevents accidental directory traversal and keeps
      # game-line identifiers consistent across configuration.

      def self.valid_directory_name?(name)
        /\A[a-z0-9_-]+\z/.match?(name)
      end


    end
  end
end
