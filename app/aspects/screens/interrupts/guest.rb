# frozen_string_literal: true

module Terminus
  module Aspects
    module Screens
      module Interrupts
        # Renders guest screen.
        class Guest
          include Deps[
            "aspects.screens.creator",
            "aspects.screens.positioner",
            view: "views.screens.interrupts.guest.show"
          ]

          def call device, at: Time.now
            if device.screen_duration_until(at).positive?
              creator.call(content: String.new(view.call), **device.screen_attributes("guest"))
            else
              positioner.call device.id, direction: :forward
            end
          end
        end
      end
    end
  end
end
