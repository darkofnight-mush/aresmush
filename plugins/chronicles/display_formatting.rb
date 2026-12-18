module AresMUSH
  module Chronicles

    # ============================================================
    # SHARED DISPLAY FORMATTING
    # ============================================================
    #
    # PURPOSE:
    #
    # Integrates Chronicles displays with the native Ares skin.
    #
    # Ares already provides configurable borders, colors, and
    # titled-line presentation through its own ERB templates.
    #
    # Chronicles reuses that infrastructure rather than defining
    # an independent color scheme.
    #
    # DESIGN DECISIONS:
    #
    # - Use native Ares tokens for ordinary borders.
    # - Use the native titled-line renderer for full headings.
    # - Reuse configured skin colors and brackets.
    # - Distinguish external borders from internal section dividers.
    # - Preserve Chronicle's fixed-width character sheet layout.
    # - Calculate visible widths before applying color tokens.
    # - Keep mechanical data and calculations out of formatting.
    # - Never modify the host game's skin configuration.
    #
    # CUSTOM GEOMETRY:
    #
    # Ares's native titled-line renderer assumes a width of 78.
    #
    # Narrower titled segments support the character sheet's
    # side-by-side columns while retaining native skin styling.
    #
    # ============================================================

    module DisplayFormatting

      WIDTH = 78

      # Native Ares border substitutions respect the game's skin
      # and the normal client display processing pipeline.

      def themed_header
        "%lh"
      end

      def themed_footer
        "%lf"
      end

      def themed_divider
        "%ld"
      end

      # Use the actual native Ares ERB renderer for full-width
      # titled headings.
      #
      # Centering preserves the established Chronicles layout.
      # Merge into an independent style hash so the game's
      # configured default style is not modified.

      def themed_heading(title)
        template = LineWithTextTemplate.new(title, nil)

        template.style = template.style.merge(
          "text_position" => "center"
        )

        template.render
      end

      # Render an internal titled segment using hyphens and
      # native skin colors and brackets.
      #
      # External headings retain native titled-line styling.
      # Internal sections consistently use hyphen borders.
      #
      # The native title highlighting convention is preserved.

      def themed_segment(title, width:, leading: 2)
        template = LineWithTextTemplate.new(title, nil)

        color = template.color
        pattern = "-"
        left_bracket = template.left_bracket
        right_bracket = template.right_bracket

        available = width - leading -
          left_bracket.length - right_bracket.length

        if available < 1
          raise ArgumentError, "Insufficient titled segment width."
        end

        text = title.to_s[0, available]

        trailing = width - leading -
          left_bracket.length - text.length -
          right_bracket.length

        left = border_pattern(pattern, leading)
        right = border_pattern(pattern, trailing)

        "#{color}#{left}#{left_bracket}" \
          "%xn%xh#{text}%xn" \
          "#{color}#{right_bracket}#{right}%xn"
      end

      private

      # Wrap labels to a specified visible width.
      #
      # Preserve complete statistic and subtype names.
      #
      # Used by character sheets and administrative tables.
      # Long individual words may span multiple lines.

      def wrap_display_label(label, width)
        raise ArgumentError, "Invalid label width." if width < 1

        lines = []
        current = ""

        label.to_s.split(/\s+/).each do |word|
          if word.length > width
            unless current.empty?
              lines << current
              current = ""
            end

            while word.length > width
              lines << word[0, width]
              word = word[width..-1]
            end
          end

          candidate = current.empty? ?
            word : "#{current} #{word}"

          if candidate.length > width
            lines << current
            current = word
          else
            current = candidate
          end
        end

        lines << current unless current.empty?
        lines.empty? ? [""] : lines
      end


      # Repeat multi-character skin patterns to an exact visible
      # width, without including color tokens in width calculations.

      def border_pattern(pattern, width)
        return "" if width <= 0

        repeats = (width + pattern.length - 1) / pattern.length

        (pattern * repeats)[0, width]
      end

    end
  end
end
