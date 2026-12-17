# frozen_string_literal: true

module Terminus
  module Aspects
    module Screens
      module Interrupts
        # Pauses or unpauses screen.
        class Pause
          include Deps["aspects.screens.positioner", device_repository: "repositories.device"]

          def call device, at: Time.now
            id = device.id

            if device.paused?
              device_repository.update id, paused_at: nil
              positioner.call id, direction: :forward
            else
              device_repository.update id, paused_at: at
              positioner.call id, direction: :none
            end
          end
        end
      end
    end
  end
end
