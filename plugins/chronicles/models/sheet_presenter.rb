module AresMUSH
  module Chronicles

    class SheetPresenter

      TOTAL_WIDTH ||= 78
      LEFT_WIDTH  ||= 30
      RIGHT_WIDTH ||= 46
      GAP         ||= 2

      FIELD_WIDTH ||= LEFT_WIDTH - 6   # tightened spacing

      def initialize(char)
        @char = char
        @data = ChroniclesChar.for_char(char).chronicles || {}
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
          footer
        ]
      end

      # ------------------------------------------------------------
      # HEADER / FOOTER
      # ------------------------------------------------------------
      def header
        "[ CHARACTER SHEET ]".center(TOTAL_WIDTH, "=")
      end

      def footer
        "=" * TOTAL_WIDTH
      end

      # ------------------------------------------------------------
      # DIVIDERS (NEW)
      # ------------------------------------------------------------
      def section_divider(title)
        text = "--[ #{title} ]"
        "#{text}#{'-' * (TOTAL_WIDTH - text.length)}"
      end

      def dual_divider(left, right)
        left_text  = "--[ #{left} ]"
        right_text = "[ #{right} ]"

        right_start = LEFT_WIDTH + GAP

        left_section = left_text + "-" * (right_start - left_text.length)
        remaining = TOTAL_WIDTH - left_section.length - right_text.length

        "#{left_section}#{right_text}#{'-' * remaining}"
      end

      def right_divider(title)
        text = "--[ #{title} ]"
        "#{text}#{'-' * (RIGHT_WIDTH - text.length)}"
      end

      # ------------------------------------------------------------
      # FIELD FORMATTERS
      # ------------------------------------------------------------
      def field(label, value, width = FIELD_WIDTH)
        "#{label.ljust(width)} #{value.to_s.rjust(2)}"
      end

      def compact_field(label, value, width = 13)   # slightly tighter
        "#{label.ljust(width)} #{value.to_s.rjust(2)}"
      end

      def safe_stat(name, fallback = 0)
        Chronicles::Stats.get(@char, name) || fallback
      end

      def truncate(text, width)
        return "" if !text
        text.length > width ? text[0, width - 3] + "..." : text
      end

      def pretty_name(name)
        name.split('_').map(&:capitalize).join(' ')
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
      def attributes_block
        [
          section_divider("Attributes"),
          attribute_row("Mental", %w[intelligence wits resolve]),
          attribute_row("Physical", %w[strength dexterity stamina]),
          attribute_row("Social", %w[presence manipulation composure])
        ]
      end

      def attribute_row(label, stats)
        values = stats.map do |s|
          name = pretty_name(s) + ":"
          val  = Chronicles::Stats.get(@char, s)
          compact_field(name, val)
        end

        "#{label.ljust(10)} #{values.join('    ')}"
      end

      # ------------------------------------------------------------
      # SKILLS + TRAITS (SIDE-BY-SIDE)
      # ------------------------------------------------------------
      def skills_and_traits_block
        left  = build_skills
        right = build_traits

        max = [left.length, right.length].max

        left  += [""] * (max - left.length)
        right += [""] * (max - right.length)

        lines = []
        lines << dual_divider("Skills", "Other Traits")

        left.zip(right).each do |l, r|
          l = truncate(l, LEFT_WIDTH)
          r = truncate(r, RIGHT_WIDTH)

          lines << "#{l.ljust(LEFT_WIDTH)}#{' ' * GAP}#{r.ljust(RIGHT_WIDTH)}"
        end

        lines
      end

      # ------------------------------------------------------------
      # SKILLS
      # ------------------------------------------------------------
      def build_skills
        skills = Chronicles::Stats.skills

        lines = []

        skills.each do |group, stats|
          next if group == "metadata"

          penalty = group == "mental" ? "-3" : "-1"
          lines << "#{group.capitalize} (#{penalty})"
          lines << ""

          stats.each do |name, _|
            val = Chronicles::Stats.get(@char, name)

            lines << "#{pretty_name(name).ljust(FIELD_WIDTH)} #{val.to_s.rjust(2)}"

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
      def build_traits
        splat = (@data["splat"] || "").downcase

        morality = case splat
        when "mage"
          "wisdom"
        else
          "integrity"
        end

        resource = case splat
        when "mage"
          "mana"
        else
          nil
        end

        power = case splat
        when "mage"
          "gnosis"
        else
          nil
        end

        lines = []

        # Pools
        lines << field("Health:", safe_stat("health"))
        lines << field("Willpower:", safe_stat("willpower"))
        lines << field(pretty_name(resource) + ":", safe_stat(resource)) if resource
        lines << ""

        # Combat
        lines << field("Size:", safe_stat("size", 5))
        lines << field("Speed:", safe_stat("speed"))
        lines << field("Defense:", safe_stat("defense"))
        lines << field("Initiative:", safe_stat("initiative"))
        lines << ""

        # Identity
        lines << field(pretty_name(morality) + ":", safe_stat(morality))
        lines << field(pretty_name(power) + ":", safe_stat(power)) if power
        lines << ""

        # Bookkeeping
        lines << field("Beats:", "____")
        lines << field("Experiences:", "____")
        lines << ""

        # Merits / Conditions
        lines << right_divider("Merits")
        lines << "Resources 2"
        lines << "Allies 1"
        lines << ""
        lines << right_divider("Conditions")
        lines << "__________________"
        lines << "__________________"

        lines + splat_traits
      end

      # ------------------------------------------------------------
      # SPLAT EXTENSION POINT
      # ------------------------------------------------------------
      def splat_traits
        splat = @data["splat"]
        return [] if !splat

        []
      end

    end
  end
end