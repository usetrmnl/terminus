# frozen_string_literal: true

require "initable"

module Terminus
  module Aspects
    module Screens
      # Renders immediate screen interrupt for device.
      # :reek:DataClump
      class Interrupter
        include Deps[
          :i18n,
          "aspects.screens.positioner",
          "aspects.screens.interrupts.error",
          "aspects.screens.interrupts.guest",
          "aspects.screens.interrupts.identify",
          "aspects.screens.interrupts.refresh",
          "aspects.screens.interrupts.sleep",
          "aspects.screens.interrupts.wipe",
          device_repository: "repositories.device"
        ]
        include Initable[
          buttons: %w[button EXT0],
          functions: %w[restart_playlist rewind send_to_me guest_mode]
        ]

        def call device, event: nil
          if buttons.include? event then interrupt device, device.command
          elsif commands.include? event then interrupt device, event
          else sleep_pause_or_forward device
          end
        end

        private

        def interrupt original_device, command
          device = timestamp_command original_device

          case command
            when "guest" then halt_or_forward(device) { guest.call it }
            when "identify" then identify.call device
            when "pause" then pause_or_forward device
            when "screen_first", "restart_playlist" then reposition(device, direction: :first)
            when "screen_forward" then reposition(device, direction: :forward)
            when "screen_backward", "rewind" then reposition(device, direction: :backward)
            when "screen_last" then reposition(device, direction: :last)
            when "screen_refresh" then refresh.call device
            when "screen_wipe" then wipe.call device
            when "sleep" then sleep_pause_or_forward device
            else error.call device,
                            i18n.translate("aspects.screens.interrupter.invalid_command", command:)
          end
        end

        def timestamp_command device, at: Time.now
          id = device.id

          device_repository.update id, commanded_at: at
          device_repository.find id
        end

        def halt_or_forward device, at: Time.now
          if device.screen_duration_until(at).positive?
            yield device
          else
            reposition device, direction: :forward
          end
        end

        def pause_or_forward device, at: Time.now
          id = device.id

          if device.paused?
            device_repository.update id, paused_at: nil
            reposition device, direction: :forward
          else
            device_repository.update id, paused_at: at
            reposition device, direction: :none
          end
        end

        def sleep_pause_or_forward device
          if device.asleep? then sleep.call device
          elsif device.guested? || device.paused? then reposition device, direction: :none
          else reposition device, direction: :forward
          end
        end

        def reposition(device, direction:) = positioner.call(device.id, direction:)

        def commands
          @commands ||= i18n.translate("devices.shared._fields.commands")
                            .keys
                            .map(&:to_s) + functions
        end
      end
    end
  end
end
