# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Devices::Updater, :db do
  subject(:updater) { described_class.new }

  describe "#call" do
    let :validator do
      Dry::Schema.Params do
        required(:id).filled :integer

        required(:device).filled :hash do
          optional(:playlist_id).filled :integer
          optional(:label).filled :string
          optional(:refresh_rate).filled :integer
          optional(:command).filled :string
          optional(:paused_at).filled :time
        end
      end
    end

    let(:device) { Factory[:device] }
    let(:at) { Time.new 2020, 1, 1 }
    let(:playlist_repository) { Terminus::Repositories::Playlist.new }

    it "updates device" do
      item = Factory[:playlist_item, :with_playlist]
      playlist_repository.update_current_item item.playlist_id, item

      attributes = {
        id: device.id,
        device: {playlist_id: item.playlist_id, label: "Update", refresh_rate: 60}
      }
      result = updater.call(attributes, validator:)

      expect(result.success).to have_attributes(
        screen_id: item.screen_id,
        label: "Update",
        refresh_rate: 60
      )
    end

    it "keeps paused at when pause command" do
      device = Factory[:device, command: "pause", paused_at: at]
      attributes = {id: device.id, device: {command: "pause"}}
      result = updater.call(attributes, validator:)

      expect(result.success).to have_attributes(command: "pause", paused_at: at)
    end

    it "clears paused at when no longer a pause command" do
      device = Factory[:device, command: "pause", paused_at: at]
      attributes = {id: device.id, device: {command: "screen_forward"}}
      result = updater.call(attributes, validator:)

      expect(result.success).to have_attributes(command: "screen_forward", paused_at: nil)
    end
  end
end
