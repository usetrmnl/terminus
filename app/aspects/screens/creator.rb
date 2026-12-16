# frozen_string_literal: true

require "dry/monads"

module Terminus
  module Aspects
    module Screens
      # Finds or creates a screen.
      class Creator
        include Deps[
          "aspects.screens.builder",
          "aspects.screens.molder",
          repository: "repositories.screen",
          device_repository: "repositories.device"
        ]
        include Dry::Monads[:result]

        def call(**)
          molder.call(**).bind do |mold|
            screen = find mold
            screen ? Success(screen) : create(mold)
          end
        end

        private

        def find mold
          repository.find_by device_id: mold.device_id, model_id: mold.model_id, kind: mold.kind
        end

        def create mold
          Pathname.mktmpdir { |root| builder.call(mold, root).fmap { maybe_associate_device it } }
        end

        def maybe_associate_device mold
          screen = repository.create_with_image mold.output_path, mold
          device_id = screen.device_id

          device_repository.update device_id, screen_id: screen.id if device_id
          screen
        end
      end
    end
  end
end
