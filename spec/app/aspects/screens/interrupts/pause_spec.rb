# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Screens::Interrupts::Pause do
  subject(:interrupter) { described_class.new positioner:, device_repository: }

  let(:positioner) { instance_spy Terminus::Aspects::Screens::Positioner }
  let(:device_repository) { instance_spy Terminus::Repositories::Device }

  describe "#call" do
    context "when unpaused" do
      let(:device) { Factory.structs[:device] }

      it "pauses device" do
        at = Time.now

        interrupter.call(device, at:)

        expect(device_repository).to have_received(:update).with(device.id, paused_at: at)
      end

      it "uses none position" do
        interrupter.call device
        expect(positioner).to have_received(:call).with(device.id, direction: :none)
      end
    end

    context "when paused" do
      let(:device) { Factory.structs[:device, command: "pause", paused_at: Time.now] }

      it "unpauses device" do
        interrupter.call device
        expect(device_repository).to have_received(:update).with(device.id, paused_at: nil)
      end

      it "uses forward position" do
        interrupter.call device
        expect(positioner).to have_received(:call).with(device.id, direction: :forward)
      end
    end
  end
end
