# frozen_string_literal: true

ROM::SQL.migration do
  up do
    alter_table :device_log do
      set_column_type :wifi_status, String
      set_column_default :wifi_status, "disconnected"
    end

    run "DROP TYPE IF EXISTS wifi_status_enum;"
  end
end
