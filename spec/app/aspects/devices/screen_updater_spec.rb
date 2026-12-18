# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Devices::ScreenUpdater, :db do
  subject(:refresher) { described_class.new }

  describe "#call" do
    let :device do
      Terminus::Aspects::Devices::Creator.new.call(model_id: Factory[:model].id).value!
    end

    let(:playlist_repository) { Terminus::Repositories::Playlist.new }
    let(:item_repository) { Terminus::Repositories::PlaylistItem.new }
    let(:device_repository) { Terminus::Repositories::Device.new }

    it "updates to sleep screen when device is asleep" do
      allow(device).to receive(:asleep?).and_return true
      expect(refresher.call(device).screen).to have_attributes(label: /Sleep/)
    end

    it "updates to playlist current screen when device isn't asleep" do
      playlist = Factory[:playlist]
      screen = Factory[:screen, label: "Playlist"]
      item = item_repository.create_with_position playlist_id: playlist.id, screen_id: screen.id

      playlist_repository.update_current_item playlist.id, item

      updated_device = device_repository.update device.id, playlist_id: playlist.id

      expect(refresher.call(updated_device).screen_id).to eq(screen.id)
    end

    it "nullifies screen when device has no playlist" do
      device = Factory[:device]
      expect(refresher.call(device).screen_id).to be(nil)
    end

    it "nullifies screen when device has no current item for playlist" do
      playlist = Factory[:playlist]
      device = Factory[:device, playlist_id: playlist.id]

      expect(refresher.call(device).screen_id).to be(nil)
    end
  end
end
