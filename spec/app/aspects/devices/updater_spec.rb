# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Devices::Updater, :db do
  subject(:updater) { described_class.new }

  describe "#call" do
    let :validator do
      Dry::Schema.Params do
        required(:id).filled :integer

        required(:device).filled :hash do
          optional(:label).filled :string
          optional(:refresh_rate).filled :integer
          optional(:command).filled :string
          optional(:paused_at).filled :time
        end
      end
    end

    let(:device) { Factory[:device] }

    it "updates device" do
      attributes = {id: device.id, device: {label: "Update", refresh_rate: 60}}
      result = updater.call(attributes, validator:)

      expect(result.success).to have_attributes(label: "Update", refresh_rate: 60)
    end

    it "keeps paused at when pause command" do
      now = Time.now
      device = Factory[:device, command: "pause", paused_at: now]
      attributes = {id: device.id, device: {command: "pause"}}
      result = updater.call(attributes, validator:)

      expect(result.success).to have_attributes(command: "pause", paused_at: now)
    end

    it "keeps paused at when screen refresh command" do
      now = Time.now
      device = Factory[:device, command: "screen_refresh", paused_at: now]
      attributes = {id: device.id, device: {command: "screen_refresh"}}
      result = updater.call(attributes, validator:)

      expect(result.success).to have_attributes(command: "screen_refresh", paused_at: now)
    end

    it "clears paused at when no longer a pause command" do
      device = Factory[:device, command: "pause", paused_at: Time.now]
      attributes = {id: device.id, device: {command: "screen_forward"}}
      result = updater.call(attributes, validator:)

      expect(result.success).to have_attributes(command: "screen_forward", paused_at: nil)
    end

    it "clears paused at when no longer a screen refresh command" do
      device = Factory[:device, command: "screen_refresh", paused_at: Time.now]
      attributes = {id: device.id, device: {command: "screen_forward"}}
      result = updater.call(attributes, validator:)

      expect(result.success).to have_attributes(command: "screen_forward", paused_at: nil)
    end
  end
end
