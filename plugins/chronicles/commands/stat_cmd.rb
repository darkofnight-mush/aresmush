module AresMUSH
  module Chronicles

    class StatCmd
      include CommandHandler
      include CommandSupport

      attr_accessor :stat_name

      def parse_args
        self.stat_name = cmd.args&.strip
      end

      def check
        return "Which stat?" if !stat_name

        result = Chronicles::Stats.resolve_stat(stat_name, enactor)

        return "Stat not found." if result[:error] == :not_found
        return "Did you mean: #{result[:matches].join(', ')}?" if result[:error] == :ambiguous

        nil
      end

      def handle
        result = Chronicles::Stats.resolve_stat(stat_name, enactor)

        return client.emit("Stat not found.") if result[:error] == :not_found
        return client.emit("Did you mean: #{result[:matches].join(', ')}?") if result[:error] == :ambiguous

        name = result[:stat]
        stat_data = Chronicles::Stats.get_stat(name, enactor)

        return client.emit("Stat not found.") if !name || !stat_data

        client.emit "#{name.titleize}"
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