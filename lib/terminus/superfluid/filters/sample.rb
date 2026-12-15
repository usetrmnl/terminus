# frozen_string_literal: true

module Terminus
  module Superfluid
    module Filters
      Sample = -> collection { collection.sample }
    end
  end
end
