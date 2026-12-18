module AresMUSH
  module Chronicles

    class StatCmd
      include CommandHandler
      include CommandSupport
      include DisplayFormatting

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
          return Chronicles::Stats.subtype_error_message(
            result,
            stat_name
          ) || "Stat not found: #{stat_name}"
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

      # Subtype definitions can be inspected without ownership.
      #
      # Constrained subtype choices are supplied by configuration.
      # Freeform subtypes accept a player-defined identifier.

      def display_subtype_information(definition)
        if definition["subtype_name"]
          emit_reference_field(
            "Subtype",
            Chronicles::Stats.display_name(definition["subtype_name"])
          )
        else
          client.emit "Subtype: Required"
        end

        case definition["subtype_mode"]
        when "freeform"
          client.emit "Subtype Selection: Player-defined"

        when "constrained"
          choices = Array(definition["subtypes"]).map do |name|
            Chronicles::Stats.display_name(name)
          end

          client.emit "Available Subtypes:"
          choices.each do |choice|
            client.emit "  - #{choice}"
          end
        end
      end

      # Display informational fields within the standard
      # 78-character presentation width.
      #
      # Long words are preserved rather than truncated.

      def emit_reference_field(label, value)

        return if value.nil?

        words = value.to_s.split(/\s+/)

        return if words.empty?

        width = 78
        continuation = "  "
        line = label ? "#{label}:" : ""

        words.each do |word|

          separator = line.empty? ? "" : " "

          if line.length + separator.length + word.length <= width

            line += separator + word

          else

            client.emit line unless line.empty?

            while word.length > width - continuation.length

              client.emit(
                continuation + word[0, width - continuation.length]
              )

              word = word[(width - continuation.length)..-1]

            end

            line = continuation + word

          end

        end

        client.emit line unless line.strip.empty?

      end

      # Merit metadata is descriptive at this stage.
      #
      # Displaying prerequisites does not imply that they
      # have been mechanically evaluated or satisfied.

      def display_merit_reference_information(definition)

        if definition["historical"] == true
          client.emit "Historical: Setting-specific Merit"
        end

        emit_reference_field(
          "Prerequisites (reference only)",
          definition["prerequisite_text"]
        )

        Array(definition["notes"]).each do |note|
          emit_reference_field("Note", note)
        end

      end


      def handle
        name = @resolved_stat
        stat_data = @stat_data

        # Convert canonical storage keys into readable display names.
        # Use the same formatting convention as the stats command.
        display_name = Chronicles::Stats.display_name(name)

        client.emit themed_heading("STATISTIC DEFINITION")
        client.emit ""
        emit_reference_field(nil, display_name)

        if stat_data["kind"]
          kind = Chronicles::Stats.display_name(stat_data["kind"])
          kind += " (Style)" if stat_data["style"] == true
          client.emit "Type: #{kind}"
        end

        if stat_data["category"]
          category = Chronicles::Stats.display_name(stat_data["category"])
          client.emit "Category: #{category}"
        end

        if stat_data["kind"] == "merit"
          client.emit(
            "Available Ratings: #{Chronicles::Stats.merit_rating_summary(stat_data)}"
          )
        end

        if stat_data["subtype"] == true
          display_subtype_information(stat_data)
        end

        if stat_data['abbrev']
          client.emit "Abbrev: #{stat_data['abbrev']}"
        end

        emit_reference_field("Description", stat_data["description"])

        if stat_data["kind"] == "merit"
          display_merit_reference_information(stat_data)
        end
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
          emit_reference_field("Source", "#{book}, p. #{page}")
        elsif book
          emit_reference_field("Source", book)
        elsif page
          emit_reference_field("Source", page)
        end

        client.emit ""
        client.emit themed_footer
      end

    end
  end
end