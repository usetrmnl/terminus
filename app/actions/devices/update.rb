# frozen_string_literal: true

module Terminus
  module Actions
    module Devices
      # The update action.
      class Update < Action
        include Deps[
          :htmx_layout,
          "aspects.devices.updater",
          repository: "repositories.device",
          model_repository: "repositories.model",
          playlist_repository: "repositories.playlist",
          show_view: "views.devices.show"
        ]

        contract Contracts::Devices::Update

        protected

        def handle request, response
          parameters = request.params
          device = repository.find parameters[:id]

          halt :unprocessable_content unless device

          case updater.call parameters.to_h, validator: contract
            in Success(device)
              response.render show_view, device:, layout: htmx_layout.call(request)
            in Failure(result) then render_errors device, request, response
          end
        end

        private

        def render_errors device, request, response
          parameters = request.params

          response.render view,
                          models: model_repository.all,
                          playlists: playlist_repository.all,
                          device:,
                          fields: parameters[:device],
                          errors: parameters.errors[:device],
                          layout: htmx_layout.call(request)
        end
      end
    end
  end
end
