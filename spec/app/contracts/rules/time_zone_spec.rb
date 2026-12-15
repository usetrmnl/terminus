# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Contracts::Rules::TimeZone do
  subject(:contract) { simulation.new }

  let :simulation do
    implementation = described_class

    Class.new Dry::Validation::Contract do
      params { required(:user).hash { optional(:time_zone).filled :string } }

      rule(user: :time_zone, &implementation)
    end
  end

  describe "#call" do
    it "answers success with valid time zone" do
      result = contract.call user: {time_zone: "America/New_York"}
      expect(result.success?).to be(true)
    end

    it "answers success when time zone is missing" do
      result = contract.call user: {}
      expect(result.success?).to be(true)
    end

    it "answers failure with invalid time zone" do
      result = contract.call user: {time_zone: "Bogus/Zone"}
      expect(result.errors.to_h).to eq(user: {time_zone: ["must be a valid time zone"]})
    end
  end
end
