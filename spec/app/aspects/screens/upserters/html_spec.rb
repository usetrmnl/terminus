# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Screens::Upserters::HTML, :db do
  subject(:upserter) { described_class.new }

  include_context "with screen mold"

  describe "#call" do
    let(:model) { Factory[:model] }

    it "answers screen" do
      result = upserter.call mold.with(model_id: model.id)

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
  end

  describe "#inspect" do
    it "has inspected attributes" do
      expect(upserter.inspect).to match_inspection(sanitizer: "Terminus::Aspects::Sanitizer")
    end
  end
end
