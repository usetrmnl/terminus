# frozen_string_literal: true

require "securerandom"

module Terminus
  module Aspects
    module Firmware
      module Models
        # Models data for API setup responses.
        Setup = Data.define :api_key, :image_url, :message, :status, :is_paired do
          def self.for device, settings: Hanami.app[:settings]
            new api_key: device.api_key,
                image_url: %(#{settings.api_uri}/assets/setup.bmp),
                message: "Welcome to Terminus!",
                status: 200,
                is_paired: true
          end

          def initialize(**)
            super(
              api_key: Core::EMPTY_STRING,
              image_url: nil,
              message: "Device not registered.",
              status: 404,
              is_paired: false,
              **
            )
          end

          def to_json(*) = to_h.to_json(*)
        end
      end
    end
  end
end
