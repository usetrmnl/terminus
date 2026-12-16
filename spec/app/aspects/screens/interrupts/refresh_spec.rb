# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Screens::Interrupts::Refresh, :db do
  subject(:interrupter) { described_class.new positioner:, job: }

  let(:job) { class_spy Terminus::Jobs::Extensions::Screen }
  let(:positioner) { instance_spy Terminus::Aspects::Screens::Positioner }

  describe "#call" do
    let(:device) { Factory[:device, model_id: model.id] }
    let(:model) { Factory[:model] }

    it "switches to previous playlist item" do
      interrupter.call device
      expect(positioner).to have_received(:call).with(device.id, direction: :backward)
    end

    it "enqueues job when screen and associated extension exist" do
      extension = Factory[:extension]
      screen = Factory[:screen, model_id: model.id, extension_id: extension.id]
      device = Factory[:device, screen_id: screen.id]

      interrupter.call device

      expect(job).to have_received(:perform_async)
    end

    it "doesn't enqueue job when screen has no associated extension" do
      screen = Factory[:screen, model_id: model.id]
      device = Factory[:device, screen_id: screen.id]

      interrupter.call device

      expect(job).not_to have_received(:perform_async)
    end

    it "doesn't enqueue job when screen isn't found" do
      interrupter.call device
      expect(job).not_to have_received(:perform_async)
    end

    it "answers new screen when not found" do
      expect(interrupter.call(device).success).to have_attributes(
        label: "#{device.label} (Refresh)",
        name: "refresh_#{device.id}",
        image_attributes: hash_including(
          metadata: hash_including(
            filename: "refresh_#{device.id}.png",
            mime_type: "image/png",
            width: 800,
            height: 480
          )
        )
      )
    end

    it "answers existing screen when found" do
      screen = Factory[
        :screen,
        model_id: model.id,
        label: "#{device.label} (Refresh)",
        name: "refresh_#{device.id}"
      ]

      device = Factory[:device, model_id: model.id, screen_id: screen.id]

      expect(interrupter.call(device).success).to have_attributes(
        label: "#{device.label} (Refresh)",
        name: "refresh_#{device.id}",
        image_attributes: hash_including(
          metadata: hash_including(
            filename: "refresh_#{device.id}.png",
            mime_type: "image/png",
            width: 800,
            height: 480
          )
        )
      )
    end
  end
end
