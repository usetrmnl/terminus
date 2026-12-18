# frozen_string_literal: true

require "dry/monads"
require "initable"
require "refinements/hash"

module Terminus
  module Aspects
    module Devices
      # Updates existing device.
      class Updater
        include Deps["aspects.devices.screen_updater", repository: "repositories.device"]
        include Initable[pausable_commands: ["pause"]]
        include Dry::Monads[:result]

        using Refinements::Hash

        def call attributes, validator:
          validator.call(attributes).to_monad.bind { update it.to_h }
        end

        private

        def update data
          id, attributes = data.values_at :id, :device
          device = repository.update id, **maybe_clear_paused_at(attributes)

          if device
            Success screen_updater.call(device)
          else
            Failure "Unable to find device: #{id}."
          end
        end

        def maybe_clear_paused_at attributes
          return attributes if pausable_commands.include? attributes[:command]

          attributes.merge! paused_at: nil
        end
      end
    end
  end
end
