# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Screens::Interrupts::Guest, :db do
  subject(:interrupter) { described_class.new positioner: }

  let(:positioner) { instance_spy Terminus::Aspects::Screens::Positioner }

  describe "#call" do
    let(:device) { Factory[:device, model_id: model.id, commanded_at: Time.now] }
    let(:model) { Factory[:model] }

    it "answers existing screen when found" do
      screen = Factory[
        :screen,
        model_id: model.id,
        device_id: device.id,
        label: "#{device.label} (Guest)",
        name: "guest_#{device.id}",
        kind: "guest"
      ]

      expect(interrupter.call(device).success).to have_attributes(
        id: screen.id,
        label: "#{device.label} (Guest)",
        name: "guest_#{device.id}"
      )
    end

    it "answers new screen when not found" do
      expect(interrupter.call(device).success).to have_attributes(
        label: "#{device.label} (Guest)",
        name: "guest_#{device.id}",
        image_attributes: hash_including(
          metadata: hash_including(
            filename: "guest_#{device.id}.png",
            mime_type: "image/png",
            width: 800,
            height: 480
          )
        )
      )
    end

    it "forwards position when screen duration has expired" do
      device = Factory[:device, model_id: model.id, screen_duration: 0]

      interrupter.call device

      expect(positioner).to have_received(:call).with(device.id, direction: :forward)
    end
  end
end
