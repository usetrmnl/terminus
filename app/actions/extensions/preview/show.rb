# frozen_string_literal: true

require "initable"

module Terminus
  module Actions
    module Extensions
      module Preview
        # The show action.
        class Show < Action
          include Deps[
            "aspects.extensions.generator",
            repository: "repositories.extension",
            view: "views.extensions.dynamic"
          ]
          include Initable[csp: "sandbox allow-scripts"]

          params do
            required(:id).filled :integer
            required(:model_id).filled :integer
            required(:device_id).maybe :integer
          end

          protected

          def handle request, response
            id, model_id, device_id = request.params.to_h.values_at :id, :model_id, :device_id
            extension = repository.find id

            halt :not_found unless extension

            response.set_header "Content-Security-Policy", policy_for(response)
            response.render view, content: content_for(extension, model_id, device_id)
          end

          private

          def policy_for response
            [response.headers["Content-Security-Policy"], csp].compact.join "; "
          end

          def content_for extension, model_id, device_id
            case generator.call(extension, model_id:, device_id:)
              in Success(content) then content
              in Failure(message) then message
              else "Unable to render body for extension: #{extension.id}."
            end
          end
        end
      end
    end
  end
end
