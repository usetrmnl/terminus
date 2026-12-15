# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Devices::Defaulter do
  subject(:builder) { described_class.new }

  describe "#call" do
    let(:at) { Time.new 2020, 1, 1 }

    it "answers random defaults" do
      expect(builder.call).to match(
        api_key: match_device_api_key,
        firmware_update: true,
        image_timeout: 0,
        label: match_device_label,
        mac_address: match_mac_address,
        refresh_rate: 900,
        screen_duration: 0,
        command: "screen_forward",
        setup_at: kind_of(Time)
      )
    end

    it "answers exact defaults" do
      randomizer = class_double SecureRandom, hex: "abc123", alphanumeric: "abc123"
      mac_address_builder = instance_double Proc, call: "02:A1:B2:C3:D4:E5"
      builder = described_class.new(randomizer:, mac_address_builder:)

      expect(builder.call(at:)).to eq(
        api_key: "abc123",
        firmware_update: true,
        image_timeout: 0,
        label: "Device abc123",
        mac_address: "02:A1:B2:C3:D4:E5",
        refresh_rate: 900,
        screen_duration: 0,
        command: "screen_forward",
        setup_at: at
      )
    end
  end
end
