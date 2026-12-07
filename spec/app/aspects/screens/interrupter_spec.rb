# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Screens::Interrupter, :db do
  subject(:interrupter) { described_class.new positioner: }

  let(:positioner) { instance_spy Terminus::Aspects::Screens::Positioner }

  describe "#call" do
    let(:device) { Factory[:device] }

    it "updates device commanded at" do
      device = Factory[:device, command: "screen_first"]
      interrupter.call device, event: "screen_first"

      expect(Terminus::Repositories::Device.new.find(device.id).commanded_at).to be_a(Time)
    end

    it "doesn't update device commanded at when there is no event" do
      device = Factory[:device]
      interrupter.call device

      expect(Terminus::Repositories::Device.new.find(device.id).commanded_at).to be(nil)
    end

    it "processes guest command" do
      device = Factory[:device, command: "guest"]
      guest = instance_spy Terminus::Aspects::Screens::Interrupts::Guest
      interrupter = described_class.new(guest:)

      interrupter.call device, event: "button"

      expect(guest).to have_received(:call).with(kind_of(Terminus::Structs::Device))
    end

    it "uses none direction when event is unknown and comand is guest (not expired)" do
      device = Factory[:device, command: "guest", commanded_at: Time.now]
      interrupter.call device

      expect(positioner).to have_received(:call).with(device.id, direction: :none)
    end

    it "processes guest command and forwards position when screen duration has expired" do
      device = Factory[:device, command: "guest", screen_duration: 0]

      interrupter.call device, event: "button"

      expect(positioner).to have_received(:call).with(device.id, direction: :forward)
    end

    it "processes identify command" do
      device = Factory[:device, command: "identify"]
      identify = instance_spy Terminus::Aspects::Screens::Interrupts::Identify
      interrupter = described_class.new(identify:)

      interrupter.call device, event: "button"

      expect(identify).to have_received(:call).with(kind_of(Terminus::Structs::Device))
    end

    context "when pause command is paused" do
      let(:device) { Factory[:device, command: "pause"] }
      let(:device_repository) { Terminus::Repositories::Device.new }

      it "updates paused at" do
        interrupter.call device, event: "button"
        expect(device_repository.find(device.id).paused_at).to be_a(Time)
      end

      it "uses none direction" do
        interrupter.call device, event: "button"
        expect(positioner).to have_received(:call).with(device.id, direction: :none)
      end

      it "uses none direction when paused with timer event" do
        interrupter.call device, event: "button"
        interrupter.call device, event: "timer"

        expect(positioner).to have_received(:call).with(device.id, direction: :none)
      end
    end

    context "when pause command is unpaused" do
      let(:device) { Factory[:device, command: "pause", paused_at: Time.now] }
      let(:device_repository) { Terminus::Repositories::Device.new }

      it "removes paused at" do
        interrupter.call device, event: "button"
        expect(device_repository.find(device.id).paused_at).to be(nil)
      end

      it "uses forward direction" do
        interrupter.call device, event: "button"
        expect(positioner).to have_received(:call).with(device.id, direction: :forward)
      end
    end

    it "processes screen first command" do
      device = Factory[:device, command: "screen_first"]
      interrupter.call device, event: "screen_first"

      expect(positioner).to have_received(:call).with(device.id, direction: :first)
    end

    it "processes restart playlist command (alias: screen first)" do
      interrupter.call device, event: "restart_playlist"

      expect(positioner).to have_received(:call).with(device.id, direction: :first)
    end

    it "processes screen backward command" do
      device = Factory[:device, command: "screen_backward"]
      interrupter.call device, event: "screen_backward"

      expect(positioner).to have_received(:call).with(device.id, direction: :backward)
    end

    it "processes rewind command (alias: screen backward)" do
      interrupter.call device, event: "rewind"

      expect(positioner).to have_received(:call).with(device.id, direction: :backward)
    end

    it "processes screen forward command" do
      device = Factory[:device, command: "screen_forward"]
      interrupter.call device, event: "screen_forward"

      expect(positioner).to have_received(:call).with(device.id, direction: :forward)
    end

    it "processes screen last command" do
      device = Factory[:device, command: "screen_last"]
      interrupter.call device, event: "screen_last"

      expect(positioner).to have_received(:call).with(device.id, direction: :last)
    end

    it "processes screen wipe command" do
      device = Factory[:device, command: "screen_wipe"]
      wipe = instance_spy Terminus::Aspects::Screens::Interrupts::Wipe
      interrupter = described_class.new(wipe:)

      interrupter.call device, event: "button"

      expect(wipe).to have_received(:call)
    end

    it "processes screen refresh command" do
      device = Factory[:device, command: "screen_refresh"]
      refresh = instance_spy Terminus::Aspects::Screens::Interrupts::Refresh
      interrupter = described_class.new(refresh:)

      interrupter.call device, event: "button"

      expect(refresh).to have_received(:call)
    end

    it "processes sleep command" do
      device = Factory[:device, command: "sleep"]
      sleep = instance_spy Terminus::Aspects::Screens::Interrupts::Sleep
      interrupter = described_class.new(sleep:)

      interrupter.call device, event: "button"

      expect(sleep).to have_received(:call).with(kind_of(Terminus::Structs::Device))
    end

    it "processes sleep command and forwards position when screen duration has expired" do
      device = Factory[:device, command: "sleep", screen_duration: 0]
      interrupter.call device, event: "button"

      expect(positioner).to have_received(:call).with(device.id, direction: :forward)
    end

    it "uses none direction when event is unknown and device is paused" do
      device = Factory[:device, command: "pause", paused_at: Time.now]
      interrupter.call device

      expect(positioner).to have_received(:call).with(device.id, direction: :none)
    end

    it "forwards to next screen when event is unknown" do
      device = Factory[:device]
      interrupter.call device

      expect(positioner).to have_received(:call).with(device.id, direction: :forward)
    end

    it "processes EXT0 event" do
      device = Factory[:device, command: "screen_first"]
      interrupter.call device, event: "EXT0"

      expect(positioner).to have_received(:call).with(device.id, direction: :first)
    end

    it "renders error screen for invalid command" do
      device = Factory[:device, command: "bogus"]
      error = instance_spy Terminus::Aspects::Screens::Interrupts::Error
      interrupter = described_class.new(error:)

      interrupter.call device, event: "button"

      expect(error).to have_received(:call).with(
        kind_of(Terminus::Structs::Device),
        "Invalid device command: bogus. Please check your device's settings."
      )
    end

    context "when device is asleep" do
      subject(:interrupter) { described_class.new positioner:, sleep: }

      let(:sleep) { instance_spy Terminus::Aspects::Screens::Interrupts::Sleep }

      before { allow(device).to receive(:asleep?).and_return(true) }

      it "remains asleep when button isn't pressed" do
        interrupter.call device, event: "timer"
        expect(sleep).to have_received(:call).with(kind_of(Terminus::Structs::Device))
      end

      it "temporarily wakes when button is pressed" do
        interrupter.call device, event: "button"

        expect(positioner).to have_received(:call).with(device.id, direction: :forward)
      end
    end
  end
end
