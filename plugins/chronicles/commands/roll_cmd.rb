module AresMUSH
  module Chronicles

    #
    # ============================================================
    # ROLL COMMAND
    #
    # Supports:
    #
    #   roll = 5
    #   roll = 6-2+1
    #   roll = Dex+Firearms+2
    #   roll again:9 diff:7 rote = Wits+Composure / shooting through fog
    #   roll 9a 6d 3e rote wp = Dex + Athletics.Climbing -1[twisted ankle] / climbing a wall
    #
    # LEFT SIDE (before =):
    #   Flags and options:
    #     again:X        → explosion threshold (default 10)
    #     diff:X         → success threshold (default 8)
    #     exceptional:X  → exceptional success threshold (default 5)
    #     rote           → reroll failures once
    #     willpower / wp → +3 dice (as modifier)
    #
    #   SHORT-HAND FLAGS:
    #     Xa   → again:X        (e.g., 9a)
    #     Xd   → diff:X         (e.g., 6d)
    #     Xe   → exceptional:X  (e.g., 3e)
    #     wp   → willpower
    #
    #   EXPLICIT FLAGS ONLY (NO PARTIAL MATCHING):
    #     diff:X, again:X, exceptional:X, exc:X
    #
    # RIGHT SIDE (after =):
    #   Dice pool expression:
    #     numbers and/or stats with + / -
    #
    #   LABELED MODIFIERS:
    #     -2[Heavy fog]
    #     +1[Aiming bonus]
    #
    #     IMPORTANT:
    #     - No spacing between the value and the label:
    #     - "-2[Heavy fog]" and "- 2[Heavy fog]" are valid
    #     - "- 2 [Heavy fog]" will NOT parse correctly
    #
    # COMMENT:
    #   / anything after slash is shown in output as a raw string. 
    #
    # ============================================================

    class RollCmd
      include CommandHandler
      include CommandSupport
      
      attr_accessor :pool, :base_pool, :pool_breakdown
      attr_accessor :again_threshold, :difficulty, :exceptional_threshold
      attr_accessor :flags, :comment, :unknown_stats
      attr_accessor :modifiers
      attr_accessor :specialty_total

      attr_accessor :rolls, :rote_rolls, :rote_explosions
      attr_accessor :total_successes

      attr_accessor :chance_roll, :chance_result

      # --- DEBUG TOGGLE ---
      def debug(msg)
        return unless self.flags&.include?("debug")
        client.emit_ooc("DEBUG: #{msg}")
      end

      def parse_args
        self.again_threshold = 10
        self.difficulty = 8
        self.exceptional_threshold = 5
        self.flags = []
        self.pool = nil
        self.unknown_stats = []
        self.modifiers = []
        self.specialty_total = 0
        @label_error = nil
        @expression_error = nil

        args = cmd.args || ""
        debug("RAW INPUT: #{args}")

        main, self.comment = split_outside_labels(args, "/")
        main ||= ""
        main = main.strip

        @label_error = validate_modifier_labels(main)
        return if @label_error
        self.comment = self.comment&.strip

        debug("MAIN: #{main}")
        debug("COMMENT: #{self.comment}")

        left, right = split_outside_labels(main, "=")

        debug("LEFT: #{left}")
        debug("RIGHT: #{right}")

        option_tokens = (right ? left.to_s : "").split

        debug("OPTION TOKENS: #{option_tokens}")

        option_tokens.each do |token|
          original = token
          token = token.downcase

          if token.match(/^(\d+)a$/)
            token = "again:#{$1}"
          elsif token.match(/^(\d+)d$/)
            token = "diff:#{$1}"
          elsif token.match(/^(\d+)e$/)
            token = "exceptional:#{$1}"
          elsif token == "wp"
            token = "willpower"
          end

          debug("TOKEN: #{original} → #{token}")

          if token.include?(":")
            key, value = token.split(":", 2)
            v = value.to_i

            debug("PARSED FLAG: #{key}:#{v}")

            if v <= 0
              debug("⚠️ SKIPPED FLAG (value <= 0): #{token}")
              next
            end

            case key
            when "again"
              self.again_threshold = v
            when "diff"
              self.difficulty = v
            when "exceptional", "exc"
              self.exceptional_threshold = v
            else
              debug("⚠️ UNKNOWN FLAG KEY: #{key}")
            end
          else
            self.flags << token
          end
        end

        debug("FLAGS: #{self.flags}")
        debug("AGAIN: #{self.again_threshold}, DIFF: #{self.difficulty}, EXC: #{self.exceptional_threshold}")

        if self.flags.include?("willpower")
          self.modifiers << { value: 3, label: "Willpower" }
          debug("APPLIED WILLPOWER (PRE-EVAL)")
        end

        if right
          self.pool = evaluate_pool_expression(right)
        else
          self.pool = evaluate_pool_expression(left)
        end

        # Base pool is assigned by evaluate_pool_expression.

        debug("POOL AFTER EXPRESSION: #{self.pool}")
        debug("MODIFIERS: #{self.modifiers}")
      end

      # Ares discovers named check_* validation methods.
      # Return parser errors before executing the dice engine.
      def check_pool
        return @label_error if @label_error
        return @expression_error if @expression_error
        return "You must specify a dice pool." if self.pool.nil?
        return nil
      end

      def handle

        # Never execute a roll with an invalid or missing pool.
        # This guard also protects callers that bypass the
        # normal Ares command validation lifecycle.
        validation_error = check_pool

        if validation_error
          client.emit_failure(validation_error)
          return
        end

        debug("ENTER HANDLE WITH POOL: #{self.pool}")

        if self.pool <= 0
          debug("CHANCE DIE TRIGGERED")

          self.chance_roll = rand(1..10)

          if self.chance_roll == 10
            self.chance_result = :success
          elsif self.chance_roll == 1
            self.chance_result = :dramatic_failure
          else
            self.chance_result = :failure
          end

          render_output
          return
        end

        self.rolls = []
        self.rote_rolls = []
        self.rote_explosions = []
        self.total_successes = 0

        first_roll = roll_dice(self.pool)
        debug("FIRST ROLL: #{first_roll}")

        self.rolls << first_roll
        self.total_successes += count_successes(first_roll)

        explosions = count_explosions(first_roll)
        debug("INITIAL EXPLOSIONS: #{explosions}")

        explosion_guard = 0

        while explosions > 0 && explosion_guard < 50
          explosion_guard += 1
          debug("EXPLOSION LOOP #{explosion_guard}, COUNT: #{explosions}")

          next_roll = roll_dice(explosions)
          self.rolls << next_roll
          self.total_successes += count_successes(next_roll)
          explosions = count_explosions(next_roll)
        end

        if explosion_guard >= 50
          debug("⚠️ EXPLOSION GUARD TRIPPED")
        end

        if self.flags.include?("rote")
          failures = first_roll.select { |r| r < self.difficulty }
          debug("ROTE FAILURES: #{failures}")

          unless failures.empty?
            rote_roll = roll_dice(failures.count)
            self.rote_rolls = rote_roll
            self.total_successes += count_successes(rote_roll)

            explosions = count_explosions(rote_roll)
            explosion_guard = 0

            while explosions > 0 && explosion_guard < 50
              explosion_guard += 1
              debug("ROTE EXPLOSION LOOP #{explosion_guard}")

              next_roll = roll_dice(explosions)
              self.rote_explosions << next_roll
              self.total_successes += count_successes(next_roll)
              explosions = count_explosions(next_roll)
            end
          end
        end

        debug("TOTAL SUCCESSES: #{self.total_successes}")

        render_output
      end

      private

      # ------------------------------------------------------------
      # LABEL-AWARE ARGUMENT SPLITTING
      # ------------------------------------------------------------
      #
      # Square brackets enclose descriptive modifier labels.
      # Characters inside those brackets must not be interpreted
      # as command syntax.
      #
      # Examples:
      #
      #   -2[Injury / fatigue]
      #   +1[Mr. Smith's assistance]
      #   +2[Equipment rating = 2]
      #
      # Outside labels:
      #
      #   / separates the optional roll comment.
      #   = separates roll options from the dice pool.
      #   . separates a statistic from its specialties.
      #
      # By default, split only at the first applicable delimiter.
      # Passing limit: nil splits at every applicable delimiter,
      # as required for multiple specialties.
      #
      # Nested square brackets are intentionally unsupported.
      # This helper does not interpret the contents of labels.
      #
      # ------------------------------------------------------------

      # ------------------------------------------------------------
      # MODIFIER LABEL VALIDATION
      # ------------------------------------------------------------
      #
      # Square brackets delimit descriptive modifier labels.
      #
      # Valid:
      #
      #   -2[Darkness]
      #   +1[Mr. Smith's assistance]
      #   +2[Equipment rating = 2]
      #
      # Invalid:
      #
      #   -2[Darkness
      #   -2Darkness]
      #   -2[]
      #   -2[Darkness [Heavy]]
      #
      # Reject malformed delimiters rather than silently removing
      # characters or interpreting descriptive text as statistics.
      #
      # Nested labels are intentionally unsupported.
      #
      # This method validates bracket structure only. Numerical
      # modifier interpretation remains in the pool evaluator.

      def validate_modifier_labels(text)
        opening_index = nil
        label = ""

        text.each_char.with_index do |character, index|
          case character
          when "["
            unless opening_index.nil?
              return parser_diagnostic(
                text,
                index,
                title: "Nested modifier label",
                explanation: [
                  "A modifier label cannot contain another square-bracketed label.",
                  "Use parentheses for additional information within a label."
                ],
                examples: [
                  "roll 5-2[Darkness (Heavy)]"
                ]
              )
            end

            opening_index = index
            label = ""

          when "]"
            if opening_index.nil?
              return parser_diagnostic(
                text,
                index,
                title: "Unexpected closing modifier bracket",
                explanation: [
                  "A closing bracket was encountered without a corresponding",
                  "opening bracket."
                ],
                examples: [
                  "roll 5-2[Darkness]"
                ]
              )
            end

            if label.strip.empty?
              return parser_diagnostic(
                text,
                opening_index,
                length: index - opening_index + 1,
                title: "Empty modifier label",
                explanation: [
                  "A labeled modifier must contain a description between its brackets.",
                  "If you do not need a description, omit the brackets entirely."
                ],
                examples: [
                  "roll 5-2[Darkness]",
                  "roll 5-2"
                ]
              )
            end

            opening_index = nil

          else
            label << character unless opening_index.nil?
          end
        end

        unless opening_index.nil?
          return parser_diagnostic(
            text,
            opening_index,
            title: "Unclosed modifier label",
            explanation: [
              "The modifier label beginning at character #{opening_index + 1}",
              "has no closing bracket.",
              "Every modifier label must begin with [ and end with ]."
            ],
            examples: [
              "roll 5-2[Darkness]"
            ]
          )
        end

        nil
      end

      # ------------------------------------------------------------
      # PARSER DIAGNOSTICS
      # ------------------------------------------------------------
      #
      # Produce actionable, human-readable syntax errors.
      #
      # Each diagnostic identifies:
      #
      # - The type of error.
      # - The original mechanical expression.
      # - The location of the offending character or token.
      # - An explanation of the syntax rule.
      # - Examples of valid usage.
      # - The relevant help topic.
      #
      # Character positions are zero-based internally and
      # one-based when described to players.
      #
      # The caret marker identifies the offending position.
      # Multiple carets may highlight an entire invalid token.
      #
      # DESIGN DECISIONS:
      #
      # - Explain how to correct an error, not merely that
      #   an error occurred.
      #
      # - Preserve the original expression for troubleshooting.
      #
      # - Keep diagnostic formatting separate from validation.
      #
      # - Do not silently correct malformed player input.
      #
      # FUTURE EXTENSION:
      #
      # This formatter may become a shared Chronicles utility
      # when additional command parsers require diagnostics.
      #
      # ------------------------------------------------------------

      def parser_diagnostic(text, index, title:, explanation:,
                            examples: [], length: 1)
        lines = [
          "Error: #{title}.",
          "",
          "  #{text}",
          "  " + (" " * index) + ("^" * length),
          ""
        ]

        lines.concat(explanation)

        unless examples.empty?
          lines << ""

          if examples.size == 1
            lines << "Example: #{examples.first}"
          else
            lines << "Examples: #{examples.first}"

            examples.drop(1).each do |example|
              lines << "          #{example}"
            end
          end
        end

        lines << "See: help roll"

        lines.join("\n")
      end

      def split_outside_labels(text, delimiter, limit: 2)
        parts = []
        current = ""
        inside_label = false
        inside_subtype = false

        text.to_s.each_char do |character|
          if character == "["
            inside_label = true
          elsif character == "]"
            inside_label = false
          elsif !inside_label && character == "("
            inside_subtype = true
          elsif !inside_label && character == ")"
            inside_subtype = false
          end

          if character == delimiter &&
             !inside_label &&
             !inside_subtype &&
             (limit.nil? || parts.length < limit - 1)

            parts << current
            current = ""
          else
            current << character
          end
        end

        parts << current

        parts
      end

      # ------------------------------------------------------------
      # DICE POOL TOKENIZATION
      # ------------------------------------------------------------
      #
      # Arithmetic operators divide terms only outside modifier
      # labels and parenthesized statistic subtype names.
      #
      # Whitespace inside statistic names remains meaningful.
      # Parentheses represent subtypes, not mathematical grouping.
      #
      # ------------------------------------------------------------

      def hyphenated_stat_names

        definitions = enactor ?
          Chronicles::Stats.all_stats_for(enactor) :
          Chronicles::Stats.all_stats

        names = []

        definitions.each do |key, definition|

          names << key if key.is_a?(String)

          abbreviation = definition["abbrev"]

          names << abbreviation if abbreviation.is_a?(String)

        end

        names.map do |name|
          name.downcase.strip.gsub(/\s+/, "_")
        end.select do |name|
          name.include?("-")
        end.uniq

      end

      # Determine whether the current hyphen belongs to an
      # explicitly registered statistic identifier.
      #
      # The complete remaining identifier must match.
      # Spaces around a hyphen always preserve subtraction.
      #
      # Multiple hyphens and multiword names are supported.
      #
      # Do not perform partial statistic-name matching here.

      def registered_stat_hyphen?(current, expression, index, names)

        prefix = current.sub(/\A\s*[+-]\s*/, "").lstrip

        return false if prefix.empty?
        return false if prefix.match?(/\s\z/)

        prefix = prefix.downcase.gsub(/\s+/, "_")

        suffix = expression[index..]

        names.any? do |name|

          next false unless name.start_with?("#{prefix}-")

          remaining = name[prefix.length..]

          # Spaces and underscores follow ordinary statistic
          # name normalization.

          pattern = remaining.split("_", -1).map do |part|
            Regexp.escape(part)
          end.join("[[:space:]_]+")

          matcher = /\A#{pattern}(?=\s*(?:\+|-|\.|\(|\[|\z))/i

          matcher.match?(suffix)

        end

      end


      def tokenize_pool_expression(expression)
        tokens = []
        current = ""
        closing = nil
        opening_index = nil
        hyphenated_names = nil

        expression.each_char.with_index do |character, index|

          if closing
            if character == closing
              closing = nil
            elsif closing == ")" && ["(", "[", "]"].include?(character)
              @expression_error = parser_diagnostic(
                expression, index,
                title: "Invalid subtype delimiter",
                explanation: [
                  "Statistic subtypes cannot contain nested delimiters."
                ],
                examples: ["roll Status (Police) + Strength"]
              )
              return nil
            end

            current << character
            next
          end

          case character
          when "[", "("
            closing = character == "[" ? "]" : ")"
            opening_index = index
            current << character

          when "]", ")"
            @expression_error = parser_diagnostic(
              expression, index,
              title: "Unexpected closing delimiter",
              explanation: ["No matching opening delimiter exists."],
              examples: ["roll Status (Police)"]
            )
            return nil

          when "+", "-"

            if character == "-"

              hyphenated_names ||= hyphenated_stat_names

              if registered_stat_hyphen?(
                current,
                expression,
                index,
                hyphenated_names
              )

                current << character
                next

              end

            end

            term = current.strip

            if term.empty? && tokens.empty?
              current = character
              next
            end

            if term.empty? || ["+", "-"].include?(term)
              @expression_error = parser_diagnostic(
                expression, index,
                title: "Missing dice pool term",
                explanation: [
                  "Each arithmetic operator must be followed by a statistic or number."
                ],
                examples: ["roll Strength + Brawl - 2"]
              )
              return nil
            end

            tokens << term
            current = character

          else
            current << character
          end
        end

        if closing
          @expression_error = parser_diagnostic(
            expression, opening_index,
            title: "Unclosed delimiter",
            explanation: ["The expression requires a closing #{closing}."],
            examples: ["roll Status (Police)", "roll 5-2[Darkness]"]
          )
          return nil
        end

        final = current.strip

        if ["+", "-"].include?(final)
          @expression_error = parser_diagnostic(
            expression, expression.length - 1,
            title: "Incomplete dice pool expression",
            explanation: ["A dice pool cannot end with an arithmetic operator."],
            examples: ["roll Strength + Brawl"]
          )
          return nil
        end

        tokens << final unless final.empty?

        tokens
      end

      # Prepare terms once and use a single character resolver
      # containing all requested statistic instances.

      def prepare_pool_terms(tokens)
        tokens.map do |token|
          explicit = token.start_with?("+", "-")
          sign = token.start_with?("-") ? -1 : 1
          value = token.sub(/\A[+-]/, "").strip

          parts = split_outside_labels(
            value, ".", limit: nil
          ).map(&:strip)

          base = parts.shift

          numeric = /\A(\d+)(?:\s*\[(.*)\])?\z/.match(base)

          result = nil

          unless numeric
            result = Chronicles::Stats.resolve_stat(base, enactor)

            unless result[:error] || result[:parent]
              definition = Chronicles::Stats.get_stat(base, enactor)

              if definition && definition["subtype"] == true
                result = { error: :subtype_required }
              end
            end
          end

          {
            explicit: explicit,
            sign: sign,
            base: base,
            specialties: parts,
            numeric: numeric,
            result: result
          }
        end
      end

      def evaluate_pool_expression(expr)
        return nil if !expr

        debug("EVAL START: #{expr}")

        tokens = tokenize_pool_expression(expr)

        return nil unless tokens && !tokens.empty?

        debug("TOKENS: #{tokens}")

        terms = prepare_pool_terms(tokens)

        total = 0
        self.pool_breakdown = []

        # Reuse a single character-aware resolver throughout
        # the roll. Base ratings, effective ratings, and
        # modifier explanations must use the same data.
        additional_stats = terms.map do |term|
          result = term[:result]
          result[:stat] if result && result[:parent]
        end.compact

        resolver = Chronicles::Stats.resolver_for(
          enactor,
          additional_stats: additional_stats
        )

        terms.each_with_index do |term, index|
          explicit = term[:explicit]
          sign = term[:sign]
          base = term[:base]
          specialties = term[:specialties]
          match = term[:numeric]

          if match
            num = match[1].to_i
            label = match[2]

            debug("NUMBER: #{num}, LABEL: #{label}")

            # RAW NUMERIC BASE POOLS
            #
            # An initial unsigned and unlabeled number establishes
            # the base dice pool.
            #
            # Example:
            #
            #   roll 5-2[Darkness]+1[Aiming]
            #
            # Base Pool: 5
            # Modifiers: -2 (Darkness), +1 (Aiming)
            #
            # Signed or labeled numbers remain modifiers.
            # This classification does not change the final pool.

            if index.zero? && !explicit && label.nil?
              total += num

              self.pool_breakdown << {
                name: nil,
                value: num,
                type: :number,
                sign: 1,
                specialties: [],
                explicit: false
              }

              next
            end

            if label
              self.modifiers << {
                value: sign * num,
                label: label.strip
              }
            else
              self.modifiers << {
                value: sign * num,
                label: nil
              }
            end

          else
            result = term[:result]
            debug("STAT RESOLVE: #{base} → #{result}")

            if result[:error]
              debug("⚠️ UNKNOWN STAT: #{base}")
              self.unknown_stats << base
              stat_value = 0
              key = base
            else
              key = result[:stat].to_s.strip.downcase
              stat_value = resolver.base(key)
              effective_value = resolver.effective(key)

              # Persistent adjustments are added to the roll
              # modifier collection exactly once.
              append_persistent_modifiers(resolver, key, sign)

              debug("STAT VALUE: #{key} = #{stat_value}")

              bonus = 0
              resolved_specialties = []

              specialties.each do |spec|
                resolved = Chronicles::Stats.resolve_specialty(enactor, key, spec)
                debug("SPECIALTY: #{spec} → #{resolved}")

                if resolved.nil?
                  debug("⚠️ UNKNOWN SPECIALTY: #{key}.#{spec}")
                  self.unknown_stats << "#{key}.#{spec}"
                  self.modifiers << { value: 0, label: "Unknown Specialty (#{key.capitalize}: #{spec})" }
                elsif resolved.is_a?(Hash) && resolved[:error] == :ambiguous
                  client.emit_ooc("Ambiguous specialty '#{spec}': #{resolved[:matches].join(', ')}")
                else
                  if Chronicles::Stats.specialty_active?(enactor, key, resolved)
                    if effective_value > 0
                      resolved_specialties << resolved
                      bonus += 1
                    end
                  end
                end
              end

              # Specialty contributions follow the sign of
              # their associated statistic.
              self.specialty_total += sign * bonus

              self.pool_breakdown << {
                name: key,
                value: stat_value,
                type: :stat,
                sign: sign,
                specialties: resolved_specialties,
                explicit: explicit
              }
            end

            total += sign * stat_value
          end
        end

        modifier_total = self.modifiers.map { |m| m[:value] }.sum
        debug("TOTAL BEFORE MODS: #{total}")
        debug("MODIFIER TOTAL: #{modifier_total}")

        self.base_pool = total

        # Each mechanical contribution is counted once:
        #
        #   Base ratings
        # + Specialty contributions
        # + Persistent and situational modifiers
        #
        # Never add effective ratings here, because their
        # persistent adjustments are already represented
        # in the modifier collection.

        final = total + self.specialty_total + modifier_total
        debug("FINAL POOL: #{final}")

        final
      end

      # ------------------------------------------------------------
      # PERSISTENT MODIFIER PRESENTATION
      # ------------------------------------------------------------
      #
      # Convert resolver contributions into the same modifier
      # structure used by situational bonuses and penalties.
      #
      # Direct example:
      #
      #   +2 (Strength: Honing the Form)
      #
      # Indirect example:
      #
      #   +1 (Size -> Health: Giant)
      #
      # Partial contributions use their actual mechanical effect,
      # not necessarily the original modifier's full value.
      #
      # Subtracted statistics reverse the sign of their associated
      # modifier contributions.
      #
      # This method does not modify character data or perform
      # independent stat calculations.
      #
      # The resolver remains the authoritative calculation engine.

      def append_persistent_modifiers(resolver, key, sign)
        resolver.modifier_breakdown(key).each do |entry|
          source_stat = Chronicles::Stats.display_name(entry["stat"])
          target_stat = Chronicles::Stats.display_name(key)

          label = if entry["stat"] == key
            source_stat
          else
            "#{source_stat} -> #{target_stat}"
          end

          reason = entry["reason"].to_s.strip

          label += ": #{reason}" unless reason.empty?

          self.modifiers << {
            value: sign * entry["value"],
            label: label
          }
        end
      end

      def roll_dice(n)
        debug("ROLLING #{n} DICE")
        Array.new(n) { rand(1..10) }
      end

      def count_successes(roll)
        roll.count { |r| r >= self.difficulty }
      end

      def count_explosions(roll)
        roll.count { |r| r >= self.again_threshold }
      end

      def render_output
        debug("RENDER OUTPUT")
        template = File.read(File.join(Chronicles.plugin_dir, "templates", "roll.erb"))
        client.emit ERB.new(template, trim_mode: "-").result(binding)
      end

    end
  end
end