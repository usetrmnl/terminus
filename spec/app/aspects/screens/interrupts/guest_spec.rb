# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Screens::Interrupts::Guest, :db do
  subject(:interrupter) { described_class.new device_repository: }

  let(:device_repository) { instance_spy Terminus::Repositories::Device }

  describe "#call" do
    let(:device) { Factory[:device, model_id: model.id] }
    let(:model) { Factory[:model] }

    context "with existing screen" do
      let :screen do
        Factory[
          :screen,
          model_id: model.id,
          device_id: device.id,
          label: "#{device.label} (Guest)",
          name: "guest_#{device.id}",
          kind: "guest"
        ]
      end

      before { screen }

      it "answers screen" do
        expect(interrupter.call(device).success).to have_attributes(
          id: screen.id,
          label: "#{device.label} (Guest)",
          name: "guest_#{device.id}"
        )
      end

      it "updates device's current screen ID" do
        interrupter.call device
        expect(device_repository).to have_received(:update).with(device.id, screen_id: screen.id)
      end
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

    it "updates device's current screen ID" do
      interrupter.call device

      expect(device_repository).to have_received(:update).with(
        device.id,
        screen_id: kind_of(Integer)
      )
    end
  end
end
