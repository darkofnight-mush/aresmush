module AresMUSH
  module Chronicles

    class SheetPresenter
      include DisplayFormatting

      TOTAL_WIDTH ||= 78
      LEFT_WIDTH  ||= 30
      RIGHT_WIDTH ||= 46
      GAP         ||= 2

      FIELD_WIDTH ||= LEFT_WIDTH - 6   # tightened spacing

      # CHARACTER SHEET DATA
      #
      # Each presenter uses one character-aware stat registry
      # and one resolver for the entire sheet rendering.
      #
      # DESIGN DECISIONS:
      #
      # - Use the same calculation engine as dice rolls and
      #   other mechanical systems.
      #
      # - Reuse calculated ratings and derived statistics
      #   rather than constructing a resolver for every field.
      #
      # - A presenter represents a snapshot of the character.
      #   Create a new presenter when rendering another sheet.
      #
      # - Presentation must not modify permanent ratings.
      #
      # FORMATTING REQUIREMENT:
      #
      # Changes to data retrieval must preserve the existing
      # fixed-width sheet layout, including column boundaries,
      # rating alignment, indentation, and intentional spacing.
      #
      # Do not change formatting constants merely to accommodate
      # new mechanical definitions without reviewing the layout.

      def initialize(char)
        @char = char
        @data = ChroniclesChar.for_char(char).chronicles || {}
        @definitions = Chronicles::Stats.character_definitions(
          char,
          data: @data
        )

        @resolver = StatResolver.new(
          @definitions,
          @data,
          modifiers: @data["modifiers"] || []
        )
      end

      # ------------------------------------------------------------
      # PUBLIC ENTRY
      # ------------------------------------------------------------
      def lines
        [
          header,
          "",
          *top_block,
          "",
          *attributes_block,
          "",
          *skills_and_traits_block,
          "",
          *administrative_overrides_block,
          footer
        ]
      end

      # ------------------------------------------------------------
      # HEADER / FOOTER
      # ------------------------------------------------------------
      # ============================================================
      # ADMINISTRATIVE OVERRIDE PRESENTATION
      # ============================================================
      #
      # Administrative overrides replace normal base ratings.
      #
      # Mechanical modifiers remain a separate system and are
      # represented by the existing base(effective) notation.
      #
      # This section identifies active administrative exceptions
      # and the normal ratings that selective clearing restores.
      #
      # DESIGN DECISIONS:
      #
      # - Omit the section when no overrides exist.
      # - Reuse the presenter's character data and resolver.
      # - Do not include effective ratings or temporary modifiers.
      # - Include obsolete overrides for administrative review.
      # - Preserve established character sheet formatting.
      # - Leave attribution and timestamps to sheet/overrides.
      # - Never modify character data during presentation.
      #
      # ============================================================

      def administrative_overrides_block
        records = @data["admin_overrides"] || {}

        return [] if records.empty?

        row_format = "%-38s %18s %20s"

        lines = [
          section_divider("Administrative Overrides"),
          "",
          format(
            row_format,
            "Statistic",
            "Normal Rating",
            "Override"
          ),
          themed_divider
        ]

        records.sort_by { |key, record| key }.each do |key, record|
          name = pretty_name(key)

          normal = if @definitions.key?(key)
            @resolver.normal_base(key)
          else
            name += " (unavailable)"
            "--"
          end

          name_lines = wrap_display_label(name, 38)

          lines << format(
            row_format,
            name_lines.shift,
            normal,
            record["value"]
          )

          name_lines.each do |continuation|
            lines << format(
              row_format,
              continuation,
              "",
              ""
            )
          end
        end

        lines << ""

        lines
      end

      def header
        themed_heading("CHARACTER SHEET")
      end

      def footer
        themed_footer
      end

      # ------------------------------------------------------------
      # DIVIDERS (NEW)
      # ------------------------------------------------------------
      def section_divider(title)
        themed_segment(title, width: TOTAL_WIDTH, leading: 2)
      end

      def dual_divider(left, right)
        # The first title occupies the left column and the gap.
        # The second title begins at the established right boundary.

        left_section = themed_segment(
          left,
          width: LEFT_WIDTH + GAP,
          leading: 2
        )

        right_section = themed_segment(
          right,
          width: RIGHT_WIDTH,
          leading: 0
        )

        left_section + right_section
      end

      def right_divider(title)
        themed_segment(title, width: RIGHT_WIDTH, leading: 2)
      end

      # ------------------------------------------------------------
      # FIELD FORMATTERS
      # ------------------------------------------------------------
      # FIXED-WIDTH RATING FORMATTING
      #
      # Ratings normally occupy two characters. Modified ratings
      # may require additional space, such as 3(5) or 10(12).
      #
      # Longer ratings borrow unused space from the label field
      # rather than shifting the following fields.
      #
      # Examples:
      #
      #   Strength:      3
      #   Strength:   3(5)
      #
      # Both fields occupy the same total width.
      #
      # Labels are shortened only when necessary to accommodate
      # the rating. Mechanical values are not silently truncated.
      #
      # Preserve the original field widths for unmodified ratings.

      # Wrap long statistic names at word boundaries.
      #
      # Exceptionally long individual words may span multiple
      # lines rather than being discarded or abbreviated.


      # Use the existing rating position for the first line.
      # Continuation lines preserve the rest of the label.

      def wrapped_rating_fields(label, value, width = FIELD_WIDTH)
        rating = value.to_s.rjust(2)
        label_width = width + 2 - rating.length

        parts = wrap_display_label(label, label_width)

        first = format_rating_field(parts.shift, value, width)

        [first] + parts.map { |part| "  #{part}" }
      end

      def field(label, value, width = FIELD_WIDTH)
        format_rating_field(label, value, width)
      end

      def compact_field(label, value, width = 13)
        format_rating_field(label, value, width)
      end

      def format_rating_field(label, value, width)
        rating = value.to_s.rjust(2)

        label_width = width + 2 - rating.length

        if label_width < 1
          raise ArgumentError, "Rating exceeds available sheet field width: #{value}"
        end

        label = label.to_s[0, label_width]

        "#{label.ljust(label_width)} #{rating}"
      end

      # BASE AND CURRENT RATINGS
      #
      # Display the base rating by itself when unchanged.
      # Otherwise display base(current).
      #
      # Examples:
      #
      #   3       Unmodified rating
      #   3(5)    Increased rating
      #   3(1)    Decreased rating
      #   3(0)    Rating reduced to zero
      #
      # Derived statistics use the same resolver as ordinary
      # statistics, so indirect modifiers appear automatically.
      #
      # This method does not apply modifiers or change stored
      # ratings. It only formats calculated values.

      def display_rating(name)
        base = @resolver.base(name)
        current = @resolver.effective(name)

        base == current ? base.to_s : "#{base}(#{current})"
      end

      def safe_stat(name, fallback = 0)
        @definitions.key?(name) ? display_rating(name) : fallback
      end

      def truncate(text, width)
        return "" if !text
        text.length > width ? text[0, width - 3] + "..." : text
      end

      def pretty_name(name)
        Chronicles::Stats.display_name(name)
      end

      # ------------------------------------------------------------
      # TOP BLOCK
      # ------------------------------------------------------------
      def top_block
        format_fields([
          ["Name:", @char.name],
          ["Player:", @char.handle || "____"],
          ["Chronicle:", @data["chronicle"] || "____"],
          ["Concept:", @data["concept"] || "____"],
          ["Virtue:", @data["virtue"] || "____"],
          ["Vice:", @data["vice"] || "____"],
          ["Template:", @data["splat"] || "Mortal"],
          ["Age:", @data["age"] || "____"]
        ])
      end

      def format_fields(pairs)
        max = pairs.map { |l, _| l.length }.max
        pairs.map { |l, v| "#{l.ljust(max)} #{v}" }
      end

      # ------------------------------------------------------------
      # ATTRIBUTES
      # ------------------------------------------------------------
      # CONFIGURATION-DRIVEN ATTRIBUTES
      #
      # Retrieve applicable Attributes from the character's
      # active mechanical definitions.
      #
      # Preserve the established character sheet category order.
      # Individual Attributes retain their YAML declaration order.
      #
      # Additional configured categories appear after the
      # standard categories without requiring presenter changes.
      #
      # The existing attribute_row method remains responsible
      # for field widths, spacing, and rating alignment.

      def attributes_block
        groups = definitions_by_category("attribute")

        preferred_order = %w[mental physical social]
        order = (preferred_order + groups.keys).uniq

        rows = order.filter_map do |category|
          next unless groups.key?(category)

          attribute_row(
            pretty_name(category),
            groups[category].keys
          )
        end

        [section_divider("Attributes")] + rows
      end

      # Groups active stat definitions by mechanical category.
      #
      # The registry preserves configuration declaration order.
      # This method does not sort, modify, or recalculate traits.
      #
      # Reusable by other character sheet sections.

      def definitions_by_category(kind)
        groups = {}

        @definitions.each do |name, definition|
          next unless definition["kind"] == kind

          category = definition["category"]
          groups[category] ||= {}
          groups[category][name] = definition
        end

        groups
      end

      def attribute_row(label, stats)
        values = stats.map do |s|
          name = pretty_name(s) + ":"
          val  = display_rating(s)
          compact_field(name, val)
        end

        "#{label.ljust(10)} #{values.join('    ')}"
      end

      # ------------------------------------------------------------
      # SKILLS + TRAITS (SIDE-BY-SIDE)
      # ------------------------------------------------------------
      def skills_and_traits_block
        left = build_skills
        right = build_traits

        max = [left.length, right.length].max

        left += [""] * (max - left.length)
        right += [""] * (max - right.length)

        lines = []
        lines << dual_divider("Skills", "Other Traits")

        left.zip(right).each do |l, r|
          # The left column always contains ordinary text.

          left_field = truncate(l, LEFT_WIDTH).ljust(LEFT_WIDTH)

          # Apply section colors after determining column geometry.
          #
          # Colored headings already occupy RIGHT_WIDTH visible
          # characters and must not be truncated or padded again.

          right_field = if r.is_a?(Hash) && r.key?(:section_title)
            right_divider(r[:section_title])
          else
            truncate(r, RIGHT_WIDTH).ljust(RIGHT_WIDTH)
          end

          lines << "#{left_field}#{' ' * GAP}#{right_field}"
        end

        lines
      end

      # ------------------------------------------------------------
      # SKILLS
      # ------------------------------------------------------------
      def build_skills
        skills = definitions_by_category("skill")

        lines = []

        skills.each do |group, stats|
          next if group == "metadata"

          penalty = group == "mental" ? "-3" : "-1"
          lines << "#{group.capitalize} (#{penalty})"
          lines << ""

          stats.each do |name, _|
            val = display_rating(name)

            lines << field(pretty_name(name), val)

            resolved = Chronicles::Stats.resolve_stat(name, @char)

            if resolved && !resolved[:error]
              key = resolved[:stat]
              specs = Chronicles::Stats.specialties_for(@char, key)

              specs.each do |s|
                lines << "  - #{pretty_name(s)}"
              end
            end
          end

          lines << ""
        end

        lines
      end

      # ------------------------------------------------------------
      # TRAITS (REORDERED + SPLAT-AWARE)
      # ------------------------------------------------------------
      # GAME-LINE TRAIT PRESENTATION
      #
      # Game-line configuration identifies the primary morality
      # and supernatural power traits.
      #
      # The presenter must not hardcode individual game lines.
      # Administrators can introduce new templates without
      # modifying this method.
      #
      # Only traits present in the active mechanical registry
      # are eligible for display.
      #
      # Expendable resources are intentionally excluded until
      # the resource system can provide current and maximum
      # values rather than misleading default ratings.

      def build_traits
        splat = @data["splat"]

        template = if Loader.enabled?(splat)
          Loader.template(splat)
        else
          {}
        end

        morality = template["morality_stat"] || "integrity"
        power = template["power_stat"]

        lines = []

        # Pools
        lines << field("Health:", safe_stat("health"))
        lines << field("Willpower:", safe_stat("willpower"))

        lines << ""

        # Combat
        lines << field("Size:", safe_stat("size", 5))
        lines << field("Speed:", safe_stat("speed"))
        lines << field("Defense:", safe_stat("defense"))
        lines << field("Initiative:", safe_stat("initiative"))
        lines << ""

        # Identity
        lines << field(pretty_name(morality) + ":", safe_stat(morality)) if @definitions.key?(morality)
        lines << field(pretty_name(power) + ":", safe_stat(power)) if power && @definitions.key?(power)
        # Additional character systems occupy the existing
        # right-hand column.

        # Supernatural statistics retain their configured groups.
        # Merits follow those groups and display only ratings
        # relevant to the current character.

        # Conditions, resource pools, and advancement balances
        # will be integrated when their authoritative systems
        # become available.

        lines + splat_traits + merit_traits
      end

      # ------------------------------------------------------------
      # SPLAT EXTENSION POINT
      # ------------------------------------------------------------
      # ADDITIONAL GAME-LINE TRAITS
      #
      # Automatically display registered supernatural ratings
      # that are not already represented in the main sheet.
      #
      # Examples include Arcana, Disciplines, and Renown.
      #
      # Group headings default to the configured category.
      # An optional sheet_group property may provide a more
      # appropriate display heading.
      #
      # Declaration order is preserved within each group.
      #
      # All fields use the established right-column formatter
      # so supernatural sections share the existing alignment.
      #
      # This method displays ratings, not expendable resources,
      # purchased Merits, or other specialized character records.

      # ------------------------------------------------------------
      # MERITS
      # ------------------------------------------------------------
      #
      # Merits are registered statistics, not separate records.
      #
      # Both shared and game-line-specific Merits appear here.
      # Subtyped Merits retain their independently rated instances.
      #
      # Show purchased Merits even when their effective rating
      # has been temporarily reduced to zero.
      #
      # Positive administrative overrides and mechanical ratings
      # are displayed through the same resolver used elsewhere.
      #
      # Unowned, zero-rated Merits and unqualified subtype
      # definitions do not occupy character sheet space.
      #
      # Long names wrap within the existing right-hand column.
      #
      # ------------------------------------------------------------

      def merit_traits
        names = @definitions.filter_map do |name, definition|
          next unless definition["kind"] == "merit"

          # A subtyped parent is a definition, not a character
          # statistic instance.

          next if definition["subtype"] == true &&
            !definition["subtype_name"]

          stored = @resolver.stored(name)
          base = @resolver.base(name)
          effective = @resolver.effective(name)

          next unless stored.to_i > 0 ||
            base.to_i > 0 ||
            effective.to_i > 0

          name
        end

        return [] if names.empty?

        lines = [
          "",
          { section_title: "Merits" }
        ]

        names.sort_by { |name| pretty_name(name).downcase }.each do |name|
          lines.concat(
            wrapped_rating_fields(
              pretty_name(name),
              display_rating(name)
            )
          )
        end

        lines
      end

      def splat_traits
        groups = {}
        core = Chronicles::Stats.all_stats

        template = Loader.enabled?(@data["splat"]) ?
          Loader.template(@data["splat"]) : {}

        primary = [
          template["morality_stat"],
          template["power_stat"]
        ]

        @definitions.each do |name, definition|
          next if core.key?(name)
          next if primary.include?(name)
          next if %w[attribute skill merit].include?(definition["kind"])
          next if definition["subtype"] == true && !definition["subtype_name"]

          group = definition["sheet_group"] ||
            pretty_name(definition["category"])

          groups[group] ||= []
          groups[group] << name
        end

        lines = []

        groups.each do |group, names|
          lines << ""
          # Keep section headings as structured presentation data.
          # Apply skin formatting only after column alignment.
          lines << { section_title: group }

          names.each do |name|
            lines << field(
              pretty_name(name) + ":",
              display_rating(name)
            )
          end
        end

        lines
      end

    end
  end
end