# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Structs::Device, :db do
  subject :device do
    Factory.structs[:device, image_timeout: 10, mac_address: "AA:BB:CC:11:22:33", refresh_rate: 20]
  end

  describe "#asleep?" do
    subject :device do
      Factory[
        :device,
        sleep_start_at: Time.utc(2025, 1, 1, 1, 1, 0),
        sleep_stop_at: Time.utc(2025, 1, 1, 1, 10, 0)
      ]
    end

    it "answers true when commanded date/time and screen duration are greater than now" do
      device = Factory.structs[
        :device,
        screen_duration: 100,
        command: "sleep",
        commanded_at: Time.now
      ]

      expect(device.asleep?).to be(true)
    end

    it "answers true when current time is within same day" do
      expect(device.asleep?(Time.utc(2025, 1, 1, 1, 5, 0))).to be(true)
    end

    context "when crossing midnight" do
      subject :device do
        Factory[
          :device,
          sleep_start_at: Time.utc(2025, 1, 1, 22, 0, 0),
          sleep_stop_at: Time.utc(2025, 1, 1, 5, 0, 0)
        ]
      end

      it "answers true when current time is within range" do
        expect(device.asleep?(Time.utc(2025, 1, 1, 1, 0, 0))).to be(true)
      end

      it "answers false when current time is outside range" do
        expect(device.asleep?(Time.utc(2025, 1, 1, 6, 0, 0))).to be(false)
      end
    end

    it "answers false when commanded date/time is set but screen duration is zero" do
      device = Factory.structs[:device, commanded_at: Time.now, screen_duration: 0]
      expect(device.asleep?).to be(false)
    end

    it "answers false when current time is outside same day" do
      expect(device.asleep?(Time.utc(2025, 1, 1, 1, 20, 0))).to be(false)
    end

    it "answers false when commanded, start, and end are nil" do
      expect(Factory.structs[:device].asleep?).to be(false)
    end
  end

  describe "#battery_percentage" do
    it "answers one battery charge when positive" do
      device = Factory.structs[:device, battery_charge: 75]
      expect(device.battery_percentage).to eq(75)
    end

    it "answers one hundred percent when beyond upper bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 5]
      expect(device.battery_percentage).to eq(100)
    end

    it "answers one hundred percent when in range" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 4.1]
      expect(device.battery_percentage).to eq(100)
    end

    it "answers one hundred percent when at lower bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 4.06]
      expect(device.battery_percentage).to eq(100)
    end

    it "answers ninety five percent when in range" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 4.05]
      expect(device.battery_percentage).to eq(95)
    end

    it "answers ninety five percent when at lower bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 4.02]
      expect(device.battery_percentage).to eq(95)
    end

    it "answers ninety percent when in range" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 4.01]
      expect(device.battery_percentage).to eq(90)
    end

    it "answers ninety percent when at lower bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 3.996]
      expect(device.battery_percentage).to eq(90)
    end

    it "answers eighty percent when at lower bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 3.96]
      expect(device.battery_percentage).to eq(80)
    end

    it "answers seventy percent when at lower bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 3.84]
      expect(device.battery_percentage).to eq(70)
    end

    it "answers sixty percent when at lower bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 3.72]
      expect(device.battery_percentage).to eq(60)
    end

    it "answers fifty percent when at lower bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 3.6]
      expect(device.battery_percentage).to eq(50)
    end

    it "answers fourty percent when at lower bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 3.48]
      expect(device.battery_percentage).to eq(40)
    end

    it "answers thirty percent when at lower bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 3.36]
      expect(device.battery_percentage).to eq(30)
    end

    it "answers twenty percent when at lower bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 3.24]
      expect(device.battery_percentage).to eq(20)
    end

    it "answers ten percent when at lower bound" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 3.12]
      expect(device.battery_percentage).to eq(10)
    end

    it "answers one percent when in range" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 3.1]
      expect(device.battery_percentage).to eq(1)
    end

    it "answers zero when negative" do
      device = Factory.structs[:device, battery_charge: 0, battery_voltage: 2]
      expect(device.battery_percentage).to eq(0)
    end
  end

  describe "#display_attributes" do
    it "answers display specific attributes" do
      expect(device.display_attributes).to eq(
        image_url_timeout: 10,
        maximum_compatibility: false,
        refresh_rate: 20,
        temperature_profile: "default",
        touchbar_mode: "tap",
        firmware_version: "1.2.3",
        reset_firmware: false,
        verbose_logging: "info"
      )
    end
  end

  describe "#liquid_attributes" do
    it "answers translation" do
      expect(device.liquid_attributes).to eq(
        "id" => device.id,
        "battery_percentage" => 70,
        "wifi_percentage" => 90
      )
    end
  end

  describe "#guested?" do
    it "answers true when command is guest, positive sleep duration, and commanded at is present" do
      device = Factory.structs[
        :device,
        command: "guest",
        screen_duration: 60,
        commanded_at: Time.now
      ]

      expect(device.guested?).to be(true)
    end

    it "answers false when command isn't guest" do
      device = Factory.structs[:device, command: "screen_forwared", commanded_at: Time.now]
      expect(device.guested?).to be(false)
    end

    it "answers false when command is guest and commanded at is nil" do
      device = Factory.structs[:device, command: "guest", commanded_at: nil]
      expect(device.guested?).to be(false)
    end
  end

  describe "#paused?" do
    it "answers true when command is pause and commanded at is present" do
      device = Factory.structs[:device, command: "pause", paused_at: Time.now]
      expect(device.paused?).to be(true)
    end

    it "answers false when command is pause and commanded at is nil" do
      device = Factory.structs[:device, command: "pause", paused_at: nil]
      expect(device.paused?).to be(false)
    end
  end

  describe "#refresh_rate_until_wake" do
    subject :device do
      Factory[
        :device,
        refresh_rate: 900,
        sleep_start_at: Time.utc(2025, 1, 1, 22, 0, 0),
        sleep_stop_at: Time.utc(2025, 1, 1, 5, 0, 0)
      ]
    end

    let(:now) { Time.now }

    it "answers remaining seconds when sleeping" do
      expect(device.refresh_rate_until_wake(Time.utc(2025, 1, 1, 4, 0, 0))).to eq(3_600)
    end

    it "answers remaining seconds when sleepable" do
      device = Factory.structs[:device, screen_duration: 60, command: "sleep", commanded_at: now]
      expect(device.refresh_rate_until_wake(now)).to eq(60)
    end

    it "answers fast refresh rate when refreshable" do
      device = Factory.structs[:device, command: "screen_refresh", commanded_at: now]
      expect(device.refresh_rate_until_wake(now)).to eq(15)
    end

    it "answers original refresh rate when when not sleepable" do
      device = Factory.structs[
        :device,
        refresh_rate: 60,
        screen_duration: 0,
        command: "sleep",
        commanded_at: now
      ]

      expect(device.refresh_rate_until_wake(now)).to eq(60)
    end

    it "answers remaining seconds when sleeping before midnight" do
      expect(device.refresh_rate_until_wake(Time.utc(2025, 1, 1, 23, 0, 0))).to eq(21_600)
    end

    it "answers remaining seconds when sleeping after midnight" do
      expect(device.refresh_rate_until_wake(Time.utc(2025, 1, 2, 4, 30, 15))).to eq(1_785)
    end

    it "answers one second when waking now" do
      expect(device.refresh_rate_until_wake(Time.utc(2025, 1, 2, 5, 0, 0))).to eq(1)
    end

    it "answers refresh rate when awake" do
      expect(device.refresh_rate_until_wake(Time.utc(2025, 1, 2, 12, 0, 0))).to eq(900)
    end

    it "answers refresh rate when sleep isn't configured" do
      expect(Factory.structs[:device, refresh_rate: 900].refresh_rate_until_wake).to eq(900)
    end

    context "when asleep within the same day" do
      subject :device do
        Factory[
          :device,
          refresh_rate: 900,
          sleep_start_at: Time.utc(2025, 1, 1, 1, 0, 0),
          sleep_stop_at: Time.utc(2025, 1, 1, 6, 0, 0)
        ]
      end

      it "answers remaining seconds" do
        expect(device.refresh_rate_until_wake(Time.utc(2025, 1, 1, 2, 0, 0))).to eq(14_400)
      end
    end
  end

  describe "#refreshable?" do
    let(:now) { Time.now }

    it "answers true when command is screen refresh and commaded at is within time span" do
      device = Factory.structs[:device, command: "screen_refresh", commanded_at: now]
      expect(device.refreshable?).to be(true)
    end

    it "answers false when command isn't screen refresh" do
      device = Factory.structs[:device, command: "screen_forward", commanded_at: now]
      expect(device.refreshable?).to be(false)
    end

    it "answers false when command is screen refresh but commaded at is outside time span" do
      device = Factory.structs[:device, command: "screen_forward", commanded_at: now - 16]
      expect(device.refreshable?).to be(false)
    end
  end

  describe "#slug" do
    it "answers string with no colons" do
      expect(device.slug).to eq("AABBCC112233")
    end

    it "answers empty string when slug is nil" do
      device = Factory.structs[:device, mac_address: nil]
      expect(device.slug).to eq("")
    end
  end

  describe "#screen_duration_until" do
    let(:now) { Time.now }

    it "answers remaining seconds when screen duration is positive and future commanded at" do
      device = Factory.structs[:device, screen_duration: 60, commanded_at: now + 60]
      expect(device.screen_duration_until(now)).to eq(120)
    end

    it "answers remaining seconds when screen duration is positive" do
      device = Factory.structs[:device, screen_duration: 60, commanded_at: now]
      expect(device.screen_duration_until(now)).to eq(60)
    end

    it "answers zero seconds when screen duration is zero" do
      device = Factory.structs[:device, screen_duration: 0, commanded_at: now]
      expect(device.screen_duration_until(now)).to eq(0)
    end

    it "answers zero seconds when commanded at is nil" do
      device = Factory.structs[:device, screen_duration: 60, commanded_at: nil]
      expect(device.screen_duration_until).to eq(0)
    end
  end

  describe "#screen_label" do
    it "answers label with prefix" do
      expect(device.screen_label("Welcome")).to eq("#{device.label} (Welcome)")
    end
  end

  describe "#screen_name" do
    it "answers name with kind" do
      expect(device.screen_name("welcome")).to eq("welcome_#{device.id}")
    end
  end

  describe "#screen_attributes" do
    it "answers attributes" do
      expect(device.screen_attributes("welcome")).to eq(
        device_id: device.id,
        model_id: device.model_id,
        label: "#{device.label} (Welcome)",
        name: "welcome_#{device.id}",
        kind: "welcome"
      )
    end
  end

  describe "#wifi_percentage" do
    it "answers zero when zero" do
      device = Factory.structs[:device, wifi_signal: 0]
      expect(device.wifi_percentage).to eq(0)
    end

    it "answers ten percent when extremely low" do
      device = Factory.structs[:device, wifi_signal: -100]
      expect(device.wifi_percentage).to eq(10)
    end

    it "answers ten percent when in range" do
      device = Factory.structs[:device, wifi_signal: -95]
      expect(device.wifi_percentage).to eq(10)
    end

    it "answers twenty percent when in range" do
      device = Factory.structs[:device, wifi_signal: -85]
      expect(device.wifi_percentage).to eq(20)
    end

    it "answers thirty percent when in range" do
      device = Factory.structs[:device, wifi_signal: -75]
      expect(device.wifi_percentage).to eq(30)
    end

    it "answers fourty percent when in range" do
      device = Factory.structs[:device, wifi_signal: -69]
      expect(device.wifi_percentage).to eq(40)
    end

    it "answers fifty percent when in range" do
      device = Factory.structs[:device, wifi_signal: -65]
      expect(device.wifi_percentage).to eq(50)
    end

    it "answers sixty percent when in range" do
      device = Factory.structs[:device, wifi_signal: -59]
      expect(device.wifi_percentage).to eq(60)
    end

    it "answers seventy percent when in range" do
      device = Factory.structs[:device, wifi_signal: -54]
      expect(device.wifi_percentage).to eq(70)
    end

    it "answers eighty percent when in range" do
      device = Factory.structs[:device, wifi_signal: -49]
      expect(device.wifi_percentage).to eq(80)
    end

    it "answers ninety percent when in range" do
      device = Factory.structs[:device, wifi_signal: -45]
      expect(device.wifi_percentage).to eq(90)
    end

    it "answers one hundred percent when in range" do
      device = Factory.structs[:device, wifi_signal: -25]
      expect(device.wifi_percentage).to eq(100)
    end
  end
end
