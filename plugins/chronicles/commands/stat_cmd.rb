module AresMUSH
  module Chronicles

    class StatCmd
      include CommandHandler
      include CommandSupport

      attr_accessor :stat_name

      # ============================================================
      # STAT LOOKUP VALIDATION
      # ============================================================
      #
      # Supports canonical names, configured abbreviations,
      # unique partial names, and multiword statistic names.
      #
      # Examples:
      #
      #   stat Strength
      #   stat str
      #   stat Animal Ken
      #
      # Ares invokes check_stat automatically before handle.
      #
      # Resolve the requested statistic during validation and
      # retain its definition for display. Invalid requests
      # must never reach the command's output stage.
      #
      # Character-specific definitions determine which statistics
      # are available to the requesting character.
      #
      # ============================================================

      def parse_args
        self.stat_name = cmd.args.to_s.strip

        @resolved_stat = nil
        @stat_data = nil
      end

      def check_stat
        return "Which stat? Usage: stat <name>" if stat_name.empty?

        result = Chronicles::Stats.resolve_stat(stat_name, enactor)

        if result[:error] == :ambiguous
          return "Did you mean: #{result[:matches].join(', ')}?"
        end

        if result[:error]
          return "Stat not found: #{stat_name}"
        end

        @resolved_stat = result[:stat]
        @stat_data = Chronicles::Stats.get_stat(@resolved_stat, enactor)

        return "Stat not found: #{stat_name}" unless @stat_data

        nil
      end

      # Display the previously validated statistic definition.
      #
      # Reference formatting remains independent of validation
      # so additional metadata can be introduced without changing
      # the command's argument handling.

      def handle
        name = @resolved_stat
        stat_data = @stat_data

        # Convert canonical storage keys into readable display names.
        # Use the same formatting convention as the stats command.
        display_name = name.split("_").map(&:capitalize).join(" ")

        client.emit display_name
        client.emit "Category: #{stat_data['category']}"

        if stat_data['abbrev']
          client.emit "Abbrev: #{stat_data['abbrev']}"
        end

        client.emit "Description: #{stat_data['description']}" if stat_data['description']
        # SOURCEBOOK REFERENCES
        #
        # Preferred configuration:
        #
        #   book: "Mage: The Awakening Second Edition"
        #   page: 86
        #
        # The book title includes the edition.
        # Page numbers may be integers or page-range strings.
        #
        # Book titles may be inherited from file-level metadata
        # to avoid repeating the same title for every definition.
        #
        # Older combined references remain supported:
        #
        #   page: "MtAw p. 86"
        #
        # The examples above illustrate formatting only.
        # Actual page references must be verified against sources.
        #
        # Missing references are omitted rather than invented.

        book = stat_data["book"]
        page = stat_data["page"]

        if book && page
          client.emit "Source: #{book}, p. #{page}"
        elsif book
          client.emit "Source: #{book}"
        elsif page
          client.emit "Source: #{page}"
        end
      end

    end
  end
end