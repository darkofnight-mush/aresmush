module AresMUSH
  module Chronicles

    class SheetCmd
      include CommandHandler

      def handle
        presenter = SheetPresenter.new(enactor)

        presenter.lines.each do |line|
          client.emit line
        end
      end

    end
  end
end