module AresMUSH
  module Chronicles

    # ============================================================
    # STATISTIC CATALOG
    # ============================================================
    #
    # Commands:
    #
    #   stats
    #   stats/merits
    #   merits
    #
    # Merits use the shared statistic registry and do not
    # require an independent command or persistence system.
    #
    # Catalog listings display available definitions rather
    # than owned character ratings.
    #
    # The character's template determines which Merit
    # definitions are available.
    #
    # Subtyped definitions appear once in the catalog.
    # Owned instances are displayed on the character sheet.
    #
    # All presentation uses the native Ares skin.
    #
    # ============================================================

    class StatsCmd
      include CommandHandler
      include CommandSupport
      include DisplayFormatting

      def check_syntax
        valid = case cmd.root
        when "stats"
          cmd.switch.nil? || cmd.switch_is?("merits")
        when "merits"
          cmd.switch.nil?
        else
          false
        end

        return nil if valid

        "Usage: stats or stats/merits"
      end

      def handle
        if cmd.root == "merits" || cmd.switch_is?("merits")
          display_merits
        else
          display_core_statistics
        end
      end

      private

      # Preserve the established Attributes and Skills
      # catalog while using the shared display formatter.

      def display_core_statistics
        grouped = Chronicles::Stats.grouped

        client.emit themed_heading("STATISTICS")

        [
          ["Attributes", grouped[:attributes]],
          ["Skills", grouped[:skills]]
        ].each do |title, categories|

          client.emit themed_segment(title, width: 78)

          categories.each do |category, stats|
            client.emit ""
            client.emit "#{Chronicles::Stats.display_name(category)}:"

            names = stats.keys.map do |name|
              Chronicles::Stats.display_name(name)
            end

            emit_name_list(names)
          end

          client.emit ""
        end

        client.emit "Merit definitions: stats/merits"
        client.emit themed_footer
      end

      # Display applicable Merit definitions only.
      #
      # Character-specific subtype instances are deliberately
      # not expanded for this definition catalog.

      def display_merits
        definitions = Chronicles::Stats.all_stats_for(enactor)

        groups = {}

        definitions.each do |name, definition|
          next unless definition["kind"] == "merit"

          category = definition["category"] || "other"

          groups[category] ||= {}
          groups[category][name] = definition
        end

        client.emit themed_heading("MERITS")

        if groups.empty?
          client.emit ""
          client.emit "No Merit definitions are available."
        else
          order = %w[mental physical social supernatural fighting]

          (order + groups.keys.sort).uniq.each do |category|
            next unless groups.key?(category)

            client.emit themed_segment(
              Chronicles::Stats.display_name(category),
              width: 78
            )

            groups[category].sort_by do |name, definition|
              Chronicles::Stats.display_name(name).downcase
            end.each do |name, definition|

              label = Chronicles::Stats.display_name(name)
              rating = Chronicles::Stats.merit_rating_summary(definition)

              client.emit format("%-48s %s", label, rating)
            end

            client.emit ""
          end

          client.emit "Use stat <name> to inspect a Merit definition."
        end

        client.emit themed_footer
      end

      # Wrap comma-separated names without splitting them.

      def emit_name_list(names)
        line = ""

        names.each do |name|
          candidate = line.empty? ?
            name : "#{line}, #{name}"

          if candidate.length > 78 && !line.empty?
            client.emit line
            line = name
          else
            line = candidate
          end
        end

        client.emit line unless line.empty?
      end

    end
  end
end
