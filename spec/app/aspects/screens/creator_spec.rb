# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Screens::Creator, :db do
  subject(:creator) { described_class.new }

  describe "#call" do
    let(:model) { Factory[:model] }
    let(:device) { Factory[:device, model_id: model.id] }
    let(:device_repository) { Terminus::Repositories::Device.new }

    context "with existing screen" do
      let :screen do
        Factory[
          :screen,
          model_id: model.id,
          device_id: device.id,
          label: "Welcome",
          name: "welcome",
          kind: "welcome"
        ]
      end

      before { screen }

      it "answers existing screen" do
        result = creator.call model_id: model.id,
                              device_id: device.id,
                              name: "test",
                              kind: "welcome"

        expect(result.success).to have_attributes(
          id: screen.id,
          label: "Welcome",
          name: "welcome",
          kind: "welcome"
        )
      end

      it "associates device with screen when device IDs match" do
        creator.call model_id: model.id, device_id: device.id, name: "test", kind: "welcome"
        expect(device_repository.find(device.id).screen_id).to eq(screen.id)
      end

      it "doesn't associate device with screen when device IDs don't match" do
        creator.call model_id: model.id, name: "test", kind: "welcome"
        expect(device_repository.find(device.id).screen_id).to be(nil)
      end
    end

    context "when screen doesn't exist" do
      let :screen do
        result = creator.call model_id: model.id,
                              device_id: device.id,
                              label: "Welcome",
                              name: "welcome",
                              kind: "welcome",
                              content: "<h1>Test</h1>"
        result.value!
      end

      it "answers new screen" do
        expect(screen).to have_attributes(
          model_id: model.id,
          device_id: device.id,
          label: "Welcome",
          name: "welcome",
          kind: "welcome",
          image_attributes: hash_including(
            metadata: hash_including(
              size: kind_of(Integer),
              width: 800,
              height: 480,
              filename: "welcome.png",
              mime_type: "image/png"
            )
          )
        )
      end

      it "associates device with screen when device IDs match" do
        screen_id = screen.id
        expect(device_repository.find(device.id).screen_id).to eq(screen_id)
      end

      it "doesn't associate device with screen when device IDs don't match" do
        creator.call model_id: model.id,
                     label: "Welcome",
                     name: "welcome",
                     kind: "welcome",
                     content: "<h1>Test</h1>"

        expect(device_repository.find(device.id).screen_id).to be(nil)
      end
    end
  end
end
