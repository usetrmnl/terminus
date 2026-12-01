# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Chromium::Model do
  subject :model do
    described_class[
      default_viewport: {
        width: 1920,
        height: 1080
      },
      browser_options: {
        "blink-settings" => "preferredColorScheme=1",
        "no-sandbox" => nil
      },
      maximums: {
        "renders" => 500,
        "recoveries" => 1
      },
      environment: {}
    ]
  end

  describe "#merge_options" do
    it "merges when Chrome URL is missing" do
      model = described_class[
        default_viewport: {width: 1920, height: 1080},
        browser_options: {"no-sandbox" => nil},
        environment: {"CHROME_URL" => "https://test.io"}
      ]

      options = {"test" => "example"}

      expect(model.merge_options(options)).to eq(
        "test" => "example",
        url: "https://test.io?launch=%7B%22defaultViewport%22%3A%7B%22width%22%3A1920%2C%22" \
             "height%22%3A1080%7D%2C%22args%22%3A%5B%22--no-sandbox%22%5D%7D"
      )
    end

    it "merges when Chrome URL is present" do
      options = {"test" => "example"}

      expect(model.merge_options(options)).to eq(
        "test" => "example",
        window_size: [1920, 1080],
        browser_options: {
          "blink-settings" => "preferredColorScheme=1",
          "no-sandbox" => nil
        }
      )
    end
  end

  describe "#maximum_renders" do
    it "answers maximum" do
      expect(model.maximum_renders).to eq(500)
    end
  end

  describe "#maximum_recoveries" do
    it "answers maximum" do
      expect(model.maximum_recoveries).to eq(1)
    end
  end

  describe "#url" do
    it "answers default URI" do
      expect(model.url).to eq(
        "http://localhost:3000?launch=%7B%22defaultViewport%22%3A%7B%22width%22%3A1920%2C%22height%22%3A1080%7D%2C%22args%22%3A%5B%22--blink-settings%3DpreferredColorScheme%3D1%22%2C%22--no-sandbox%22%5D%7D"
      )
    end

    it "answers custom URI" do
      model = described_class[
        default_viewport: {width: 100, height: 50},
        browser_options: {"no-sandbox" => nil},
        environment: {"CHROME_URL" => "https://test.io"}
      ]

      expect(model.url).to eq(
        "https://test.io?launch=%7B%22defaultViewport%22%3A%7B%22width%22%3A100%2C%22" \
        "height%22%3A50%7D%2C%22args%22%3A%5B%22--no-sandbox%22%5D%7D"
      )
    end
  end
end
