# frozen_string_literal: true

module Terminus
  module Aspects
    module Screens
      module Interrupts
        # Renders guest screen.
        class Guest
          include Deps[
            "aspects.screens.upserter",
            device_repository: "repositories.device",
            view: "views.screens.interrupts.guest.show"
          ]

          def call device
            upserter.call(content: String.new(view.call), **device.screen_attributes("guest"))
                    .fmap do |screen|
                      device_repository.update device.id, screen_id: screen.id
                      screen
                    end
          end
        end
      end
    end
  end
end
