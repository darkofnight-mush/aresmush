module AresMUSH
  module Chronicles

    # ============================================================
    # CHARACTER SHEET COMMAND
    # ============================================================
    #
    # PURPOSE:
    #
    # Displays a character's mechanical sheet using the shared
    # SheetPresenter.
    #
    # SUPPORTED SYNTAX:
    #
    #   sheet
    #   sheet me
    #   sheet <character>
    #
    # PERMISSIONS:
    #
    # Players may inspect their own character sheets.
    #
    # Viewing another character's sheet requires the native
    # Ares view_sheets permission.
    #
    # DESIGN DECISIONS:
    #
    # - Use native Ares character targeting.
    # - Compare character ownership using persistent IDs.
    # - Authorize access before retrieving mechanical data.
    # - Keep sheet presentation separate from command handling.
    # - Reject unsupported command switches.
    #
    # Other sheet operations are routed to their respective
    # command handlers by the Chronicles plugin entry point.
    #
    # ============================================================

    class SheetCmd
      include CommandHandler
      include CommandSupport

      attr_accessor :target

      def parse_args
        name = cmd.args.to_s.strip

        self.target = name.empty? ? nil : name
      end

      def check_actor
        return nil if enactor

        "You must be logged in to view character sheets."
      end

      def check_syntax
        return nil if cmd.root == "sheet" && cmd.switch.nil?

        "Unknown sheet command: #{cmd.root_plus_switch}"
      end

      def handle
        # The ordinary self-sheet command does not require
        # an additional character lookup.

        if target.nil?
          display_sheet(enactor)
          return
        end

        ClassTargetFinder.with_a_character(
          target, client, enactor
        ) do |model|

          unless authorized?(model)
            client.emit_failure t('dispatcher.not_allowed')
            next
          end

          display_sheet(model)
        end
      end

      private

      # Mechanical information is private unless the native
      # Ares permission system authorizes external inspection.

      def authorized?(model)
        enactor && (
          model.id == enactor.id ||
          enactor.has_permission?("view_sheets")
        )
      end

      # The presenter remains responsible for all mechanical
      # calculations and character sheet formatting.

      def display_sheet(model)
        presenter = SheetPresenter.new(model)

        presenter.lines.each do |line|
          client.emit line
        end
      end
    end
  end
end
