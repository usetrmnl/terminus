# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Screens::Upserter, :db do
  subject(:upserter) { described_class.new }

  include_context "with temporary directory"

  describe "#call" do
    let(:model) { Factory[:model] }
    let(:content) { Base64.strict_encode64 SPEC_ROOT.join("support/fixtures/test.png").read }
    let(:output_path) { temp_dir.join "test.png" }
    let(:device_repository) { Terminus::Repositories::Device.new }

    it "saves HTML as screen" do
      result = upserter.call model_id: model.id,
                             label: "Test",
                             name: "test",
                             content: "<h1>Test</h1>"

      expect(result.success).to have_attributes(
        model_id: model.id,
        name: "test",
        label: "Test",
        image_attributes: hash_including(
          metadata: hash_including(
            size: kind_of(Integer),
            width: 800,
            height: 480,
            filename: "test.png",
            mime_type: "image/png"
          )
        )
      )
    end

    it "saves preprocessed URI as screen" do
      result = upserter.call model_id: model.id,
                             label: "Test",
                             name: "test",
                             uri: SPEC_ROOT.join("support/fixtures/test.png"),
                             preprocessed: true

      expect(result.success).to have_attributes(
        model_id: model.id,
        name: "test",
        label: "Test",
        image_attributes: hash_including(
          metadata: hash_including(
            size: kind_of(Integer),
            width: 1,
            height: 1,
            filename: "test.png",
            mime_type: "image/png"
          )
        )
      )
    end

    it "saves unprocessed URI as screen" do
      result = upserter.call model_id: model.id,
                             label: "Test",
                             name: "test",
                             uri: SPEC_ROOT.join("support/fixtures/test.png")

      expect(result.success).to have_attributes(
        model_id: model.id,
        name: "test",
        label: "Test",
        image_attributes: hash_including(
          metadata: hash_including(
            size: kind_of(Integer),
            width: 800,
            height: 480,
            filename: "test.png",
            mime_type: "image/png"
          )
        )
      )
    end

    it "associates device with screen if device ID exists" do
      device = Factory[:device, model_id: model.id]

      screen = upserter.call(
        model_id: model.id,
        device_id: device.id,
        label: "Test",
        name: "test",
        content: "<h1>Test</h1>"
      ).value!

      expect(device_repository.find(device.id).screen_id).to eq(screen.id)
    end

    it "answers failure with no model ID" do
      expect(upserter.call(label: "Test", name: "test", content: "A test.")).to be_failure(
        "Unable to find model for model ID (nil) or device ID (nil)."
      )
    end

    it "answers failure with no attributes" do
      expect(upserter.call).to be_failure("Invalid attributes for screen upsert: {}.")
    end

    it "answers failure with invalid attributes" do
      expect(upserter.call(model_id: model.id, bogus: :danger)).to be_failure(
        "Invalid attributes for screen upsert: {model_id: #{model.id}, bogus: :danger}."
      )
    end
  end
end
