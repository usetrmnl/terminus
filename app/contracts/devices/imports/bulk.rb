# frozen_string_literal: true

module Terminus
  module Contracts
    module Devices
      module Imports
        # The bulk contract.
        class Bulk < Contract
          params { required(:rows).array(Device.schema) }
        end
      end
    end
  end
end
