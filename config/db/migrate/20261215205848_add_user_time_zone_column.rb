# frozen_string_literal: true

ROM::SQL.migration do
  change { add_column :user, :time_zone, String, null: false, default: "Etc/UTC" }
end
