module AresMUSH
  module Chronicles

    #
    # ============================================================
    # SET COMMAND
    #
    # Supports:
    #
    #   set Dex=3
    #   set Athletics=2
    #   set Firearms.Shooting=1
    #
    # STAT SETTING:
    #   set <stat>=<value>
    #
    # SPECIALTY SETTING:
    #   set <stat>.<specialty>=<value>
    #
    # ============================================================
    #
    # DESIGN GOALS:
    # - Simple syntax for stat and specialty management
    # - Validation through Chronicles::Stats.resolve_stat
    # - Specialty handling with dot notation
    #
    # ============================================================
    #
    # SAFE TO MODIFY:
    # - Add structural validation in check_assignment
    # - Modify success messages in handle method
    #
    # DO NOT:
    # - Bypass the shared character persistence interface
    # - Break the dot notation parsing
    #
    # ============================================================

    class SetCmd
      include CommandHandler
      include CommandSupport

      attr_accessor :stat_name, :value

      # ============================================================
      # ARGUMENT PARSING
      # ============================================================
      #
      # Supported syntax:
      #
      #   set Strength=3
      #   set Animal Ken=2
      #   set Brawl.Boxing=1
      #   set Athletics.Breath Control=1
      #
      # Parsing establishes whether an assignment is structurally
      # valid. It does not determine whether a particular rating
      # is mechanically permissible.
      #
      # DESIGN DECISIONS:
      #
      # - Missing arguments must not raise exceptions.
      # - Values must be complete whole numbers.
      # - Never silently convert malformed values using to_i.
      # - Preserve spaces within multiword names.
      # - Allow no more than one specialty separator.
      # - Preserve empty components so they can be rejected.
      #
      # ============================================================

      def parse_args
        @parse_error = nil
        @base_stat = nil
        @specialty = nil
        @resolved_stat = nil

        self.stat_name = nil
        self.value = nil

        raw = cmd.args.to_s.strip

        if raw.empty?
          @parse_error = "Usage: set <stat>=<value> or set <stat>.<specialty>=<value>"
          return
        end

        name, val = raw.split("=", 2)

        self.stat_name = name.to_s.strip

        if stat_name.empty?
          @parse_error = "A statistic name is required."
          return
        end

        if val.nil? || val.strip.empty?
          @parse_error = "A rating value is required."
          return
        end

        # Validate the complete value before converting it.
        # Signed integers are syntactically valid; rating limits
        # will be enforced by the mechanical assignment system.

        unless /\A[+-]?\d+\z/.match?(val.strip)
          @parse_error = "Rating must be a whole number."
          return
        end

        self.value = Integer(val.strip, 10)

        # Preserve trailing empty fields so that Brawl. is rejected
        # rather than interpreted as an ordinary Brawl assignment.

        parts = stat_name.split(".", -1).map(&:strip)

        if parts.size > 2
          @parse_error = "Use only one specialty separator."
          return
        end

        if parts.first.to_s.empty?
          @parse_error = "A statistic name is required."
          return
        end

        if parts.size == 2 && parts.last.empty?
          @parse_error = "A specialty name is required after the period."
          return
        end

        @base_stat = parts.first
        @specialty = parts[1]
      end

      # ============================================================
      # NATIVE COMMAND VALIDATION
      # ============================================================
      #
      # Ares automatically invokes methods beginning with check_.
      # A method named only check is not automatically invoked.
      #
      # Resolve the statistic once during validation and retain its
      # canonical key for command execution.
      #
      # Return an error string to stop execution, or nil to allow
      # the native CommandHandler to proceed to handle.
      #
      # ============================================================

      def check_assignment
        return @parse_error if @parse_error

        result = Chronicles::Stats.resolve_stat(@base_stat, enactor)

        if result[:error] == :ambiguous
          return "Ambiguous stat: #{@base_stat} could mean #{result[:matches].join(', ')}"
        end

        if result[:error]
          return "Stat not found: #{@base_stat}"
        end

        @resolved_stat = result[:stat]

        nil
      end

      # ============================================================
      # HANDLE
      #
      # Core execution:
      # 1. Use the previously validated canonical stat name
      # 2. Handle specialty vs base stat
      # 3. Persist through the shared mutation interface
      # 4. Send success message
      #
      # ============================================================

      def handle
        key = @resolved_stat

        if @specialty
          Chronicles::Stats.set_specialty(enactor, key, @specialty, value)

          # Normalize for display
          display = Chronicles::Stats.normalize_specialty(@specialty)

          if value > 0
            client.emit_success("Added specialty #{display} to #{key}.")
          else
            client.emit_success("Removed specialty #{display} from #{key}.")
          end

          return
        end

        # Delegate character persistence to the shared mutation
        # interface. Mechanical assignment rules remain separate
        # from the underlying database operations.

        ChroniclesChar.mutate(enactor) do |data|
          data[key] = value
        end

        client.emit_success("Set #{key} to #{value}.")
      end

    end
  end
end