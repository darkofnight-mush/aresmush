module AresMUSH
  module Chronicles

    # ============================================================
    # CHRONICLES COMMAND SUPPORT
    # ============================================================
    #
    # PURPOSE:
    #
    # Provides shared behavior for Chronicles command handlers
    # while preserving the native Ares command lifecycle.
    #
    # USAGE:
    #
    #   class ExampleCmd
    #     include CommandHandler
    #     include CommandSupport
    #   end
    #
    # Include CommandSupport AFTER CommandHandler so that its
    # on_command method can delegate to the native implementation
    # using super.
    #
    # ERROR HANDLING:
    #
    # The native command lifecycle includes argument parsing,
    # validation, and command execution.
    #
    # Wrapping on_command allows known Chronicles exceptions
    # to be handled regardless of which stage encounters them.
    #
    # Unexpected exceptions continue to propagate to the
    # normal Ares exception handler.
    #
    # DESIGN DECISIONS:
    #
    # - Do not modify or monkey-patch native Ares modules.
    # - Preserve native command logging and validation.
    # - Catch only explicitly recognized mechanical exceptions.
    # - Provide useful explanations to players.
    # - Record administrative diagnostics in the server log.
    # - Keep database identifiers out of player-facing messages.
    #
    # FUTURE EXTENSION:
    #
    # Additional shared command utilities may be added here
    # when multiple Chronicles commands genuinely require them.
    #
    # Do not use this module to duplicate functionality already
    # provided by the native Ares CommandHandler.
    #
    # ============================================================

    module CommandSupport

      def on_command
        super

      rescue ChroniclesChar::DuplicateRecordError => error
        Global.logger.error(
          "Chronicles persistence error: #{error.message}"
        )

        client.emit_failure(
          [
            "Error: Conflicting character records.",
            "",
            "Multiple mechanical records exist for the affected character.",
            "The requested operation cannot be safely completed until",
            "staff resolve the conflict.",
            "",
            "Please contact staff for assistance.",
            "No duplicate records have been deleted."
          ].join("\n")
        )
      end

    end
  end
end
