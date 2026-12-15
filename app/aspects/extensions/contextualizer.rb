# frozen_string_literal: true

require "core"
require "initable"
require "tzinfo"

module Terminus
  module Aspects
    module Extensions
      # Assembles the Liquid context for rendering screens.
      class Contextualizer
        include Deps[
          "aspects.models.finder",
          device_repository: "repositories.device",
          sensor_repository: "repositories.device_sensor",
          user_repository: "repositories.user"
        ]
        include Initable[timezone: TZInfo::Timezone, default_time_zone: "Etc/UTC"]

        def call extension, model_id: nil, device_id: nil
          model = finder.call(model_id:, device_id:).value_or(nil)

          {
            "extension" => extension.liquid_attributes.merge!(
              "css_classes" => (model.css_classes.join " " if model),
              "device" => load_device(device_id)
            ),
            "screen_variables" => (model.css_variables.join "\n" if model),
            "sensors" => load_sensors(device_id),
            **load_user
          }
        end

        private

        def load_device id
          device = device_repository.find id
          device ? device.liquid_attributes : Core::EMPTY_HASH
        end

        def load_sensors(device_id) = sensor_repository.where(device_id:).map(&:liquid_attributes)

        # Includes TRMNL keys for template compatibility.
        def load_user time_zone = load_time_zone
          offset = timezone.get(time_zone).observed_utc_offset
          user = {"time_zone" => time_zone, "utc_offset" => offset}

          {"trmnl" => {"user" => user.merge("time_zone_iana" => time_zone)}, "user" => user}
        end

        def load_time_zone = user_repository.first.then { it ? it.time_zone : default_time_zone }
      end
    end
  end
end
