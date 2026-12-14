# frozen_string_literal: true

module Terminus
  module Actions
    module API
      module Devices
        # The patch action.
        class Patch < Base
          include Deps["aspects.devices.updater"]
          include Initable[serializer: Serializers::Device]

          using Refines::Actions::Response

          contract Contracts::Devices::Patch

          protected

          def handle request, response
            case updater.call request.params.to_h, validator: contract
              in Success(device)
                response.with body: {data: serializer.new(device).to_h}.to_json
              in Failure(Dry::Validation::Result => result)
                unprocessable_content result, response
              else
                not_found response
            end
          end

          private

          def not_found(response) = response.with_details problem[status: :not_found]

          def unprocessable_content result, response
            response.with_details problem[
              type: "/problem_details#device_payload",
              status: :unprocessable_content,
              detail: translate("api.shared.errors.validation"),
              instance: "/api/devices",
              extensions: {errors: result.errors.to_h}
            ]
          end
        end
      end
    end
  end
end
