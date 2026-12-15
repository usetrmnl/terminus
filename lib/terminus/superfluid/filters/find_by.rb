# frozen_string_literal: true

module Terminus
  module Superfluid
    module Filters
      FindBy = -> collection, key, value { collection.find { it[key] == value } }
    end
  end
end
