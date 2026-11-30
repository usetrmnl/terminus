# frozen_string_literal: true

RSpec::Matchers.define :match_device_label do
  match { |actual| actual.match?(/[[:alnum:]].+\s[[:alnum:]]{5}/) }
end
