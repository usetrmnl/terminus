# frozen_string_literal: true

require "hanami_helper"
require "trmnl/api"

RSpec.describe Terminus::Aspects::Firmware::Synchronizer, :db do
  subject(:synchronizer) { described_class.new trmnl_api:, downloader: }

  include_context "with application dependencies"

  let :trmnl_api do
    instance_double TRMNL::API::Client,
                    firmware: Success(
                      [
                        TRMNL::API::Models::Firmware[
                          label: "TRMNL OG (2-bit)",
                          model_name: "og_plus",
                          chip_family: "ESP32-C3",
                          version: "1.2.3",
                          uri: "https://fw.trmnl.com/v2/FW1.2.3.bin",
                          versions: []
                        ]
                      ]
                    )
  end

  let(:downloader) { instance_double Terminus::Aspects::Downloader, call: download_response }

  let :download_response do
    Success(
      HTTP::Response.new(
        headers: {content_type: "application/json"},
        body: {
          data: [
            {
              label: "TRMNL OG (2-bit)",
              model: "og_plus",
              chip_family: "ESP32-C3",
              latest: "1.2.3",
              url: "https://fw.trmnl.com/v2/FW1.2.3.bin",
              versions: []
            }
          ]
        }.to_json,
        status: 200,
        version: 1.0
      )
    )
  end

  describe "#call" do
    it "answers new record with attachment" do
      Factory[:model, name: "og_plus"]

      expect(synchronizer.call).to match(
        Success(
          array_including(
            having_attributes(
              version: "1.2.3",
              attachment_attributes: {
                id: match_shrine_id(extension: :bin),
                metadata: {
                  filename: "1.2.3.bin",
                  height: nil,
                  mime_type: "application/octet-stream",
                  size: kind_of(Integer),
                  width: nil
                },
                storage: "store"
              }
            )
          )
        )
      )
    end

    it "answers existing record" do
      firmware = Factory[:firmware, version: "1.2.3"]
      model = Factory[:model, name: "og_plus"]

      Factory[:firmware_model, firmware_id: firmware.id, model_id: model.id]

      expect(synchronizer.call).to match(
        Success(
          array_including(
            having_attributes(
              version: "1.2.3",
              attachment_attributes: {}
            )
          )
        )
      )
    end

    context "with attachment errors" do
      subject(:synchronizer) { described_class.new trmnl_api:, downloader:, struct: }

      let :struct do
        class_double Terminus::Structs::Firmware,
                     new: instance_double(
                       Terminus::Structs::Firmware, upload: nil, errors: ["Danger!"], valid?: false
                     )
      end

      it "answers failure" do
        expect(synchronizer.call).to be_failure(["Danger!"])
      end

      it "logs error" do
        synchronizer.call
        expect(logger.reread).to match(/ERROR.+Danger/)
      end
    end

    context "with API client failure" do
      let(:trmnl_api) { instance_double TRMNL::API::Client, firmware: Failure("Danger!") }

      it "answers failure" do
        expect(synchronizer.call).to be_failure(["Danger!"])
      end

      it "logs error" do
        synchronizer.call
        expect(logger.reread).to match(/ERROR.+Danger/)
      end
    end

    context "with download failure" do
      let(:downloader) { instance_double Terminus::Aspects::Downloader, call: Failure("Danger!") }

      it "answers failure when model is missing" do
        expect(synchronizer.call).to be_failure(["Danger!"])
      end

      it "answers failure when model exists" do
        Factory[:model, name: "og_plus"]
        expect(synchronizer.call).to be_failure(["Danger!"])
      end

      it "logs error" do
        synchronizer.call
        expect(logger.reread).to match(/ERROR.+Danger/)
      end
    end
  end
end
