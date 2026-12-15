# auto_register: false
# frozen_string_literal: true

require "tzinfo"

module Terminus
  module Contracts
    module Rules
      TimeZone = lambda do
        next if !value || TZInfo::Timezone.all_identifiers.include?(value)

        key.failure "must be a valid time zone"
      end
    end
  end
end
