# frozen_string_literal: true

require "hanami/view"

module Terminus
  module Views
    module Parts
      # The device presenter.
      class Device < Hanami::View::Part
        include Deps[:routes, "aspects.screens.faux"]

        def battery_measurement_label minimum_voltage: 4.2
          return "Charging" if charging || battery_voltage >= minimum_voltage

          "Battery (#{helpers.format_number battery_percentage, precision: 0}%)"
        end

        def current_screen = screen_id ? screen : faux.with(id:)

        def dimensions = model.then { "#{it.width}x#{it.height}" }

        def formatted_display_profile = display_profile.capitalize

        def formatted_log_level = log_level.capitalize

        def formatted_panel_revision = panel_revision || helpers.translate("shared.none")

        def formatted_touch_bar = touch_bar.capitalize

        def translated_command = helpers.translate "devices.shared._fields.commands.#{command}"

        def version_link
          version = firmware_version || helpers.translate("shared.none")
          helpers.link_to version, routes.path(:firmwares)
        end

        def wake_description
          String(wake_reason).empty? ? helpers.translate("shared.none") : wake_reason
        end

        def wifi_measurement_label
          band = wifi_band
          band.zero? ? "WiFi (#{wifi_percentage}%)" : "#{band} GHz (#{wifi_percentage}%)"
        end
      end
    end
  end
end
