# auto_register: false
# frozen_string_literal: true

module Terminus
  module Contracts
    module Rules
      GuestScreen = lambda do
        next unless value
        next if values.dig(path.root, :command) == "guest"

        key.failure "must only be used with the guest command"
      end
    end
  end
end
