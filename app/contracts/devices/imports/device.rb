# frozen_string_literal: true

module Terminus
  module Contracts
    module Devices
      module Imports
        # The device contract.
        class Device < Contract
          params do
            required(:model_name).filled :string
            optional(:playlist_name).maybe :string
            optional(:label).filled :string
            optional(:mac_address).filled Types::MACAddress
            optional(:api_key).filled :string
            optional(:refresh_rate).filled :integer, gt?: 0
            optional(:image_timeout).filled :integer, gteq?: 0
            optional(:firmware_update).filled :bool
            optional(:display_compatibility).filled :bool
            optional(:display_profile).filled :string
            optional(:command).filled :string
            optional(:screen_duration).filled :integer, gteq?: 0
            optional(:touch_bar).filled :string
            optional(:log_level).filled :string
            optional(:sleep_start_at).maybe :string
            optional(:sleep_stop_at).maybe :string
          end

          rule :sleep_start_at, &Rules::SleepStartAt
          rule :sleep_stop_at, &Rules::SleepStopAt
        end
      end
    end
  end
end
