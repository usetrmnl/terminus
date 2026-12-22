# frozen_string_literal: true

require "core"
require "refinements/hash"

module Terminus
  module Structs
    # The device struct.
    class Device < DB::Struct
      FAST_REFRESH = 15

      using Refinements::Hash

      def asleep?(at = Time.now) = sleepable?(at) || sleeping?(at)

      def battery_percentage
        battery_charge.positive? ? battery_charge : battery_voltage_to_percent
      end

      def display_attributes at = Time.now
        {
          image_url_timeout: image_timeout,
          maximum_compatibility: display_compatibility,
          refresh_rate: refresh_rate_until_wake(at),
          temperature_profile: display_profile,
          touchbar_mode: touch_bar,
          firmware_version:,
          reset_firmware: firmware_reset,
          verbose_logging: log_level
        }
      end

      def liquid_attributes = {id:, battery_percentage:, wifi_percentage:}.stringify_keys!

      def guested?(at = Time.now) = command == "guest" && screen_duration_until(at).positive?

      def paused? = command == "pause" && paused_at.is_a?(Time)

      def refresh_rate_until_wake at = Time.now, fast: FAST_REFRESH, day: 86_400
        if sleeping? at
          at in {hour:, min:, sec:}
          [(sleep_stop_at - Sequel::SQLTime.create(hour, min, sec)).round.modulo(day), 1].max
        elsif sleepable? at then screen_duration_until at
        elsif refreshable? at then fast
        else refresh_rate
        end
      end

      def refreshable? at = Time.now, maximum: FAST_REFRESH
        command == "screen_refresh" && (...maximum).cover?(at - commanded_at)
      end

      def slug
        return Core::EMPTY_STRING unless mac_address

        mac_address.tr ":", Core::EMPTY_STRING
      end

      def screen_duration_until at = Time.now
        duration = commanded_at.to_i + screen_duration.to_i
        remainder = duration - at.to_i

        remainder.positive? ? remainder : 0
      end

      def screen_label(suffix) = "#{label} (#{suffix})"

      def screen_name(kind) = "#{kind}_#{id}"

      def screen_attributes kind
        {
          device_id: id,
          model_id:,
          label: screen_label(kind.capitalize),
          name: screen_name(kind),
          kind:
        }
      end

      def wifi_percentage
        case wifi_signal
          when 0 then 0
          when ..-91 then 10
          when -90..-81 then 20
          when -80..-71 then 30
          when -70..-67 then 40
          when -66..-62 then 50
          when -61..-57 then 60
          when -56..-52 then 70
          when -51..-47 then 80
          when -46..-40 then 90
          else 100
        end
      end

      private

      def sleepable?(now) = command == "sleep" && screen_duration_until(now).positive?

      def sleeping? at, type: Sequel::SQLTime
        return false unless sleep_start_at && sleep_stop_at

        at in {hour:, min:, sec:}
        now = type.create hour, min, sec

        if sleep_stop_at < sleep_start_at then now >= sleep_start_at || now <= sleep_stop_at
        else (sleep_start_at..sleep_stop_at).cover? now
        end
      end

      def battery_voltage_to_percent
        raw = ((battery_voltage - 3) / 0.012).round 2

        case raw
          when 88.. then 100
          when 85.. then 95
          when 83.. then 90
          when 10.. then raw.round 2
          when ..0 then 0
          else 1
        end
      end
    end
  end
end
