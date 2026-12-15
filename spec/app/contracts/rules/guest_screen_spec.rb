# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Contracts::Rules::GuestScreen do
  subject(:contract) { simulation.new }

  let :simulation do
    implementation = described_class

    Class.new Dry::Validation::Contract do
      params do
        required(:device).hash do
          optional(:screen_id).filled :integer
          optional(:command).filled :string
        end
      end

      rule(device: :screen_id, &implementation)
    end
  end

  describe "#call" do
    let :attributes do
      {
        device: {
          screen_id: 1,
          command: "guest"
        }
      }
    end

    it "answers success with valid prefix" do
      result = contract.call attributes
      expect(result.success?).to be(true)
    end

    context "with invalid command" do
      let :result do
        attributes[:device].merge! screen_id: 1, command: "screen_forward"
        contract.call attributes
      end

      it "answers failure" do
        expect(result.failure?).to be(true)
      end

      it "answers failure message" do
        expect(result.errors.to_h).to eq(
          device: {
            screen_id: ["must only be used with the guest command"]
          }
        )
      end
    end
  end
end
