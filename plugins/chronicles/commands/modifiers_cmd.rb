module AresMUSH
  module Chronicles

    # ============================================================
    # MODIFIER DISPLAY COMMAND
    # ============================================================
    #
    # SUPPORTED SYNTAX:
    #
    #   modifiers
    #   modifiers Deviant
    #   modifiers/log
    #   modifiers/log Deviant
    #
    # PURPOSE:
    #
    # Displays active mechanical modifiers and historical
    # modifier changes.
    #
    # AUTHORIZATION:
    #
    # Players may inspect their own modifiers and history.
    # Inspecting another character requires view_sheets.
    #
    # DESIGN DECISIONS:
    #
    # - Active modifiers use a compact tabular display.
    #
    # - Historical entries use a multiline format to preserve
    #   reasons, attribution, and timestamps.
    #
    # - Historical events appear in recorded order.
    #
    # - Removed modifiers appear only in the historical log.
    #
    # - UTC timestamps are explicitly identified.
    #
    # - Actor names reflect the name recorded at the time
    #   of the historical event.
    #
    # - Long reasons wrap rather than being truncated.
    #
    # - Neither display command changes mechanical ratings
    #   or modifier records.
    #
    # SAFE TO MODIFY:
    #
    # Display headings, column widths, indentation, and
    # historical entry formatting.
    #
    # Do not expose private character information without
    # checking authorization against the resolved character.
    #
    # ============================================================

    class ModifiersCmd

      include CommandHandler
      include CommandSupport
      include DisplayFormatting

      attr_accessor :target

      TOTAL_WIDTH = 78
      REASON_COLUMN = 38

      def parse_args
        name = cmd.args.to_s.strip

        self.target = name.empty? ? enactor_name : name
      end

      def check_actor
        return nil if enactor

        "You must be logged in to view modifiers."
      end

      def check_syntax
        valid = if cmd.root == "sheet"
          cmd.switch_is?("modifiers") || cmd.switch_is?("modlog")
        else
          cmd.root == "modifiers" &&
            (cmd.switch.nil? || cmd.switch_is?("log"))
        end

        return nil if valid

        "Unknown modifier inspection command: #{cmd.root_plus_switch}"
      end

      def handle
        ClassTargetFinder.with_a_character(
          target, client, enactor
        ) do |model|

          unless authorized?(model)
            client.emit_failure t('dispatcher.not_allowed')
            next
          end

          if showing_history?
            client.emit render_history(model)
          else
            client.emit render_active(model)
          end
        end
      end

      private

      # Both command forms invoke the same history display.
      def showing_history?
        if cmd.root == "sheet"
          cmd.switch_is?("modlog")
        else
          cmd.switch_is?("log")
        end
      end

      # Native Ares permissions determine whether the
      # invoking character may inspect another character.

      def authorized?(model)
        enactor && (
          model.id == enactor.id ||
          enactor.has_permission?("view_sheets")
        )
      end

      # ------------------------------------------------------------
      # ACTIVE MODIFIERS
      # ------------------------------------------------------------

      def render_active(model)
        records = Modifiers.list(model)

        lines = [
          heading("MODIFIERS: #{model.name}"),
          ""
        ]

        if records.empty?
          lines << "No active modifiers."
        else
          lines << format(
            "%-6s%-20s%8s    %s",
            "ID", "Statistic", "Modifier", "Reason"
          )

          lines << themed_divider

          records.each do |record|
            lines.concat(active_row(record))
          end
        end

        lines << ""
        lines << footer

        lines.join("\n")
      end

      # Standard columns occupy 38 characters before the
      # reason begins.
      #
      # Unusually long IDs, stat names, or adjustments use
      # a multiline fallback instead of shifting columns
      # or truncating mechanical information.

      def active_row(record)
        id = record["id"].to_s
        stat = display_stat(record["stat"])
        adjustment = format("%+d", record["value"])

        if id.length >= 6 ||
           stat.length >= 20 ||
           adjustment.length > 8

          return [
            "##{id}"
          ] + wrap_text(
            "#{stat} #{adjustment}",
            "  "
          ) + wrap_text(
            "Reason: #{record['reason']}",
            "  "
          )
        end

        prefix = format(
          "%-6s%-20s%8s    ",
          id, stat, adjustment
        )

        wrapped = wrap_text(
          record["reason"],
          " " * REASON_COLUMN
        )

        first = wrapped.shift.to_s

        [
          prefix + first[REASON_COLUMN..].to_s
        ] + wrapped
      end

      # ------------------------------------------------------------
      # MODIFIER HISTORY
      # ------------------------------------------------------------

      def render_history(model)
        records = Modifiers.history(model)

        lines = [
          heading("MODIFIER LOG: #{model.name}"),
          ""
        ]

        if records.empty?
          lines << "No recorded modifier history."
        else
          records.each do |record|
            lines.concat(history_entry(record))
            lines << ""
          end
        end

        lines << footer

        lines.join("\n")
      end

      def history_entry(record)
        removed = record["action"] == "remove"

        action = removed ? "REMOVED" : "ADDED"
        attribution = removed ? "Removed by" : "Applied by"
        reason_label = removed ? "Original reason" : "Reason"

        timestamp = display_timestamp(record["timestamp"])

        stat = display_stat(record["stat"])
        adjustment = format("%+d", record["value"])

        lines = [
          "#{timestamp} | #{action} ##{record['id']}"
        ]

        lines.concat(
          wrap_text("#{stat} #{adjustment}", "  ")
        )

        lines.concat(
          wrap_text(
            "#{reason_label}: #{record['reason']}",
            "  "
          )
        )

        lines.concat(
          wrap_text(
            "#{attribution}: #{record['actor_name']}",
            "  "
          )
        )

        if removed && record["removal_reason"]
          lines.concat(
            wrap_text(
              "Removal reason: #{record['removal_reason']}",
              "  "
            )
          )
        end

        lines
      end

      # ------------------------------------------------------------
      # DISPLAY HELPERS
      # ------------------------------------------------------------
      #
      # These methods affect presentation only.
      # Stored records retain their original values.

      def display_stat(name)
        name.to_s.split("_").map(&:capitalize).join(" ")
      end

      def display_timestamp(timestamp)
        Time.iso8601(timestamp).utc.strftime(
          "%Y-%m-%d %H:%M:%S UTC"
        )
      rescue ArgumentError, TypeError
        timestamp.to_s
      end

      def heading(text)
        themed_heading(text)
      end

      def footer
        themed_footer
      end

      # Wrap text without discarding content.
      #
      # Long individual words are divided only when necessary
      # to preserve the available display width.

      def wrap_text(text, indent = "")
        width = TOTAL_WIDTH - indent.length
        words = text.to_s.split
        lines = []
        current = ""

        words.each do |word|
          if word.length > width
            unless current.empty?
              lines << indent + current
              current = ""
            end

            while word.length > width
              lines << indent + word[0, width]
              word = word[width..]
            end
          end

          candidate = current.empty? ?
            word : "#{current} #{word}"

          if candidate.length > width
            lines << indent + current
            current = word
          else
            current = candidate
          end
        end

        lines << indent + current unless current.empty?

        lines.empty? ? [indent] : lines
      end

    end
  end
end
