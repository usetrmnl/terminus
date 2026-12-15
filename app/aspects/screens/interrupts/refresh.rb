# frozen_string_literal: true

require "initable"

module Terminus
  module Aspects
    module Screens
      module Interrupts
        # Renders refresh screen.
        class Refresh
          include Deps[
            "aspects.screens.upserter",
            "aspects.screens.positioner",
            screen_repository: "repositories.screen",
            view: "views.screens.interrupts.refresh.show"
          ]
          include Initable[job: Terminus::Jobs::Extensions::Screen]

          def call device
            positioner.call device.id, direction: :backward
            maybe_enqueue device
            upserter.call content: String.new(view.call), **device.screen_attributes("refresh")
          end

          private

          def maybe_enqueue device
            extension_id = screen_repository.find(device.screen_id).then { it.extension_id if it }
            job.perform_async extension_id, nil, device.id if extension_id
          end
        end
      end
    end
  end
end
