# frozen_string_literal: true

ROM::SQL.migration do
  change do
    alter_table :device do
      add_column :reset_reason, String
      add_column :log_level, String, null: false, default: "info"
    end
  end
end
