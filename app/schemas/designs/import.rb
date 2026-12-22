# auto_register: false
# frozen_string_literal: true

module Terminus
  module Schemas
    module Designs
      # The import schema.
      Import = Dry::Schema.Params do
        required(:version).filled Types::Version
        required(:name).filled :string
        required(:label).filled :string
        required(:mode).filled :string
        required(:content).filled :string
      end
    end
  end
end
