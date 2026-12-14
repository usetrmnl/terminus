# frozen_string_literal: true

require "dry/monads"
require "initable"

module Terminus
  module Aspects
    module Devices
      # Updates existing device.
      class Updater
        include Deps[repository: "repositories.device"]
        include Dry::Monads[:result]
        include Initable[pausable_commands: %w[pause screen_refresh]]

        def call attributes, validator:
          validator.call(attributes).to_monad.bind { update it.to_h }
        end

        private

        def update data
          id, attributes = data.values_at :id, :device
          device = repository.find id

          if device
            maybe_clear_paused_at device, attributes
            Success repository.find(repository.update(id, **attributes).id)
          else
            Failure "Unable to find device: #{id}."
          end
        end

        def maybe_clear_paused_at device, attributes
          current = device.command
          updated = attributes[:command]

          return if pausable_commands.include?(current) && pausable_commands.include?(updated)

          attributes[:paused_at] = nil
        end
      end
    end
  end
end
