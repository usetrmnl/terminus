# frozen_string_literal: true

RSpec.shared_examples "a guest screen contract" do
  it "answers success when valid" do
    attributes[:device].merge! screen_id: 1, command: "guest"
    expect(contract.call(attributes)).to be_success
  end

  it "answers success when start and end date/time are nil" do
    attributes[:device].merge! screen_id: 1, command: "screen_forward"

    expect(contract.call(attributes).errors.to_h).to eq(
      device: {
        screen_id: ["must only be used with the guest command"]
      }
    )
  end
end
