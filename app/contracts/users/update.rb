# frozen_string_literal: true

module Terminus
  module Contracts
    module Users
      # Defines user update contract.
      class Update < Contract
        params do
          required(:id).filled :integer

          required(:user).filled(:hash) do
            required(:name).filled :string
            required(:email).filled :string
            optional(:password).maybe(:string, min_size?: 10)
            optional(:time_zone).filled :string
            required(:status_id).filled :integer
          end
        end

        rule(user: :time_zone, &Rules::TimeZone)
      end
    end
  end
end
