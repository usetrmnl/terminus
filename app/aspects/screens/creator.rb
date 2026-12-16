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
            result = screen ? Success(screen) : create(mold)

            maybe_associate_device result
          end
        end

        private

        def find mold
          repository.find_by device_id: mold.device_id, model_id: mold.model_id, kind: mold.kind
        end

        def create mold
          Pathname.mktmpdir do |root|
            builder.call(mold, root).fmap { repository.create_with_image it.output_path, it }
          end
        end

        def maybe_associate_device result
          result.bind do |screen|
            device_id = screen.device_id
            device_repository.update device_id, screen_id: screen.id if device_id
          end

          result
        end
      end
    end
  end
end
