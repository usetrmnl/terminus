# frozen_string_literal: true

require "dry/monads"
require "initable"

module Terminus
  module Aspects
    module Screens
      # Updates a device's playlist current item by position.
      class Positioner
        include Deps[
          :i18n,
          :logger,
          playlist_repository: "repositories.playlist",
          item_repository: "repositories.playlist_item",
          device_repository: "repositories.device"
        ]
        include Initable[
          directions: {forward: :subsequent, backward: :previous, first: :first, last: :last}
        ]
        include Dry::Monads[:result]

        def call device, direction: :forward
          find_playlist(device).bind { |playlist| process playlist, by: direction }
                               .bind { |item| process_current_screen item, device }
        end

        private

        def find_playlist device
          id = device.playlist_id
          playlist = playlist_repository.find id

          return Success playlist if playlist

          Failure "Unable to obtain next screen. Can't find playlist with ID: #{id.inspect}."
        end

        def process playlist, by:
          if by == :none || playlist.manual?
            Success playlist.current_item
          else
            update playlist, by:
          end
        end

        def update playlist, by:
          direction = directions[by]

          return Failure "Invalid playlist direction: #{by}." unless direction

          item = find_item playlist, direction

          playlist_repository.update_current_item playlist, item
          logger.debug { "Updated playlist #{playlist.id} current item position to: #{by}." }
          Success item
        end

        def find_item playlist, direction
          playlist_id = playlist.id

          case direction
            when :previous, :subsequent
              item_repository.public_send direction,
                                          playlist_id:,
                                          position: playlist.current_item_position
            else item_repository.public_send direction, playlist_id:
          end
        end

        def process_current_screen item, device
          if item
            screen = item.screen
            device_repository.update device.id, current_screen_id: screen.id
            Success screen
          else
            Failure i18n.translate("aspects.screens.positioner.empty_playlist")
          end
        end
      end
    end
  end
end
