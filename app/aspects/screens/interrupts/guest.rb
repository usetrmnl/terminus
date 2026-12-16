# frozen_string_literal: true

module Terminus
  module Aspects
    module Screens
      module Interrupts
        # Renders guest screen.
        class Guest
          include Deps["aspects.screens.creator", view: "views.screens.interrupts.guest.show"]

          def call device
            creator.call(content: String.new(view.call), **device.screen_attributes("guest"))
          end
        end
      end
    end
  end
end
