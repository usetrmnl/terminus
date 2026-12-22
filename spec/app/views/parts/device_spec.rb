# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Views::Parts::Device, :db do
  subject(:part) { described_class.new value: device, rendering: Terminus::View.new.rendering }

  let(:device) { Factory[:device] }

  describe "#battery_measurement_label" do
    it "answers only percentage when not charging" do
      expect(part.battery_measurement_label).to eq("Battery (70%)")
    end

    it "answers charging when charging" do
      allow(device).to receive(:charging).and_return(true)
      expect(part.battery_measurement_label).to eq("Charging")
    end

    it "answers charging when battery voltage is at minimum voltage" do
      allow(device).to receive(:battery_voltage).and_return(4.2)
      expect(part.battery_measurement_label).to eq("Charging")
    end

    it "answers charging when battery voltage is higher than minimum voltage" do
      allow(device).to receive(:battery_voltage).and_return(4.5)
      expect(part.battery_measurement_label).to eq("Charging")
    end
  end

  describe "#current_screen" do
    let :device do
      Terminus::Aspects::Devices::Creator.new.call(model_id: Factory[:model].id).value!
    end

    it "answers screen when device is provisioned" do
      expect(part.current_screen).to be_a(Terminus::Structs::Screen)
    end

    context "with screen" do
      let(:device) { Factory[:device, :with_screen] }

      it "answers placeholder when device has no playlist" do
        expect(part.current_screen).to be_a(Terminus::Structs::Screen)
      end
    end

    context "without screen or playlist" do
      let(:device) { Factory.structs[:device] }

      it "answers placeholder when device has no playlist" do
        expect(part.current_screen).to eq(Terminus::Aspects::Screens::Faux[id: device.id])
      end
    end
  end

  describe "#dimensions" do
    context "with zero dimensions" do
      let(:device) { Factory[:device, model_id: model.id] }
      let(:model) { Factory[:model, width: 0, height: 0] }

      it "answers zero width and height" do
        expect(part.dimensions).to eq("0x0")
      end
    end

    it "answers custom width and height" do
      expect(part.dimensions).to eq("800x480")
    end
  end

  describe "#formatted_display_profile" do
    it "answers capitalized label" do
      expect(part.formatted_display_profile).to eq("Default")
    end
  end

  describe "#formatted_log_level" do
    it "answers capitalized label" do
      expect(part.formatted_log_level).to eq("Info")
    end
  end

  describe "#formatted_panel_revision" do
    it "answers description when present" do
      allow(device).to receive(:panel_revision).and_return("abcdef12")
      expect(part.formatted_panel_revision).to eq("abcdef12")
    end

    it "answers none when nil" do
      expect(part.formatted_panel_revision).to eq("None")
    end
  end

  describe "#formatted_touch_bar" do
    it "answers capitalized label" do
      expect(part.formatted_touch_bar).to eq("Tap")
    end
  end

  describe "#translated_command" do
    it "answers translation" do
      expect(part.translated_command).to eq("Next Screen")
    end
  end

  describe "#version_link" do
    it "answers linked version" do
      expect(part.version_link).to eq(%(<a href="/firmware">1.2.3</a>))
    end

    it "answers none link" do
      allow(device).to receive(:firmware_version).and_return(nil)
      expect(part.version_link).to eq(%(<a href="/firmware">None</a>))
    end
  end

  describe "#wake_description" do
    it "answers description when present" do
      allow(device).to receive(:wake_reason).and_return("Woken from test.")
      expect(part.wake_description).to eq("Woken from test.")
    end

    it "answers none when blank" do
      expect(part.wake_description).to eq("None")
    end
  end

  describe "#wifi_measurement_label" do
    it "answers only signal strength when band is zero" do
      expect(part.wifi_measurement_label).to eq("WiFi (90%)")
    end

    it "answers band and signal when band is positive" do
      allow(device).to receive(:wifi_band).and_return(2.4)
      expect(part.wifi_measurement_label).to eq("2.4 GHz (90%)")
    end
  end
end
