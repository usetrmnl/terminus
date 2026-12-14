# frozen_string_literal: true

module Terminus
  module Relations
    # The device relation.
    class Device < DB::Relation
      schema :device, infer: true do
        associations do
          belongs_to :model, relation: :model
          belongs_to :playlist, relation: :playlist
          belongs_to :screen, relation: :screen
          has_many :device_logs, relation: :device_log, as: :logs
          has_many :device_sensors, relation: :device_sensor, as: :sensors
        end
      end
    end
  end
end
