module AresMUSH
  module Chronicles

    require "erb"

    $:.unshift File.dirname(__FILE__)

    # Shared Chronicles behavior extends the native Ares command
    # lifecycle without modifying the engine's CommandHandler.
    require_relative "command_support"

    # Shared presentation uses the native Ares skin.
    require_relative "display_formatting"

    require_relative "commands/roll_cmd"
    require_relative "commands/set_cmd"
    require_relative "commands/sheet_cmd"
    require_relative "commands/stat_cmd"
    require_relative "commands/stats_cmd"

    # Modifier commands manage temporary mechanical adjustments
    # and expose their persistent administrative history.
    require_relative "commands/modify_cmd"
    require_relative "commands/modifiers_cmd"

    # Administrative override inspection and selective clearing.
    require_relative "commands/overrides_cmd"
    # Load configuration before the stat engine.
    # The loader owns YAML definitions and configuration caching.
    # The stat engine interprets those definitions during gameplay.
    require_relative "models/loader"
    # The resolver calculates ratings without modifying stored
    # character data. Stats provides the character-facing interface.
    require_relative "models/stat_resolver"
    require_relative "models/stats"
    require_relative "models/chronicles_char"

    # Modifiers manages active adjustments and historical records.
    # StatResolver applies active modifiers during calculation.
    # Historical records never affect mechanical calculations.
    require_relative "models/modifiers"

    # Administrative overrides preserve underlying base ratings.
    # Assignment validation enforces configured mechanical limits.
    require_relative "models/overrides"
    require_relative "models/assignments"
    require_relative 'models/sheet_presenter'

    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.shortcuts
      Global.read_config("chronicles", "shortcuts")
    end

    def self.get_cmd_handler(client, cmd, enactor)
      case cmd.root
      when "roll"
        return RollCmd

      when "stat"
        return StatCmd

      when "stats", "merits"
        return StatsCmd

      when "set"
        return SetCmd

      when "sheet"
        # The sheet namespace provides the primary interface for
        # character inspection and mechanical administration.
        #
        # Each operation retains its own command handler, validation,
        # authorization, and underlying mechanical service.
        #
        # Legacy standalone commands remain supported.

        case cmd.switch
        when "set", "override"
          return SetCmd

        when "overrides", "clear"
          return OverridesCmd

        when "modify", "unmodify"
          return ModifyCmd

        when "modifiers", "modlog"
          return ModifiersCmd

        else
          # Ordinary sheet viewing and unsupported switches are
          # handled by SheetCmd's native command validation.
          return SheetCmd
        end
      when "modify"
        return ModifyCmd
      when "modifiers"
        return ModifiersCmd
      end

      return nil
    end

    def self.get_event_handler(event_name)
      nil
    end

    def self.get_web_request_handler(request)
      nil
    end

  end
end