# frozen_string_literal: true

module Terminus
  module Aspects
    module Screens
      module Interrupts
        # Renders refresh screen.
        class Refresh
          include Deps["aspects.screens.upserter", view: "views.screens.interrupts.refresh.show"]

          def call device
            upserter.call content: String.new(view.call), **device.screen_attributes("refresh")
          end
        end
      end
    end
  end
end
