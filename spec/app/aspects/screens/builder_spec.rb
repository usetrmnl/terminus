# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Aspects::Screens::Builder, :db do
  subject(:builder) { described_class.new }

  include_context "with screen mold"
  include_context "with temporary directory"

  describe "#call" do
    let(:model) { Factory[:model] }
    let(:test_mold) { mold.with model_id: model.id }

    it "answers path with specific name and extension" do
      path = builder.call(test_mold, temp_dir).value!
      expect(path.to_s).to include("test.png")
    end

    it "answers updated mold" do
      expect(builder.call(test_mold, temp_dir)).to be_success(
        test_mold.with(
          input_path: temp_dir.join("input.png"),
          output_path: temp_dir.join("test.png")
        )
      )
    end
  end
end
