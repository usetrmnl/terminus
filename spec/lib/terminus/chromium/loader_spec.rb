# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Chromium::Loader do
  subject(:loader) { described_class.new }

  describe "#call" do
    it "loads defaults" do
      expect(loader.call).to eq(
        Terminus::Chromium::Model[
          default_viewport: {
            "width" => 1920,
            "height" => 1080
          },
          browser_options: {
            "blink-settings" => "preferredColorScheme=1",
            "disable-dev-shm-usage" => nil,
            "disable-gpu" => nil,
            "hide-scrollbars" => nil,
            "no-sandbox" => nil
          },
          maximums: {
            "renders" => 500,
            "recoveries" => 1
          }
        ]
      )
    end
  end
end
