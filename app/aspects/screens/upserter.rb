# frozen_string_literal: true

require "dry/monads"

module Terminus
  module Aspects
    module Screens
      # Creates or updates a screen.
      class Upserter
        include Deps[
          "aspects.screens.molder",
          "aspects.screens.upserters.html",
          "aspects.screens.upserters.preprocessed",
          "aspects.screens.upserters.unprocessed",
          device_repository: "repositories.device"
        ]
        include Dry::Monads[:result]

        def call **attributes
          dispatch(**attributes).fmap do |screen|
            device_id = screen.device_id

            device_repository.update device_id, screen_id: screen.id if device_id
            screen
          end
        end

        private

        def dispatch **attributes
          case attributes
            in label:, name:, content: then handle_html label:, name:, content:, **attributes
            in label:, name:, uri:, preprocessed: true
              handle_preprocessed label:, name:, content: uri, **attributes
            in label:, name:, uri: then handle_unprocessed label:, name:, content: uri, **attributes
            else Failure "Invalid attributes for screen upsert: #{attributes.inspect}."
          end
        end

        def handle_html(**) = molder.call(**).bind { html.call it }

        def handle_unprocessed(**) = molder.call(**).bind { unprocessed.call it }

        def handle_preprocessed(**) = molder.call(**).bind { preprocessed.call it }
      end
    end
  end
end
