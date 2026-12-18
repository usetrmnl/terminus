# frozen_string_literal: true

module Terminus
  module Aspects
    module Devices
      # Updates device current screen as sleep or playlist current screen.
      class ScreenUpdater
        include Deps[
          "aspects.screens.interrupts.sleep",
          playlist_repository: "repositories.playlist",
          playlist_item_repository: "repositories.playlist_item",
          device_repository: "repositories.device"
        ]

        def call device
          find_screen(device).then do |screen|
            id = device.id

            device_repository.update id, screen_id: (screen.id if screen)
            device_repository.find id
          end
        end

        private

        def find_screen device
          if device.asleep?
            sleep.call(device).value_or(nil)
          else
            find_playlist_screen device
          end
        end

        def find_playlist_screen device
          playlist_repository.find(device.playlist_id)
                             .then { playlist_item_repository.find it.current_item_id if it }
                             .then { it.screen if it }
        end
      end
    end
  end
end
