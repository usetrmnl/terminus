# frozen_string_literal: true

require "hanami_helper"

RSpec.describe Terminus::Middleware::Authenticator do
  subject(:middleware) { described_class.new proc { success }, paths: ["test"] }

  let(:success) { [200, {}, []] }

  describe "#call" do
    let(:environment) { Rack::MockRequest.env_for("/", method: :get).merge! "rodauth" => rodauth }
    let(:rodauth) { Struct.new(:require_account).new }
    let(:failure) { [302, {"Location" => "/login"}, []] }

    before { allow(rodauth).to receive(:require_account).and_throw(:halt, failure) }

    it "forces authentication with matching path" do
      environment["PATH_INFO"] = "/test"
      expect(middleware.call(environment)).to eq(failure)
    end

    it "forces authentication with escaped path" do
      environment["PATH_INFO"] = "/%74est"
      expect(middleware.call(environment)).to eq(failure)
    end

    it "skips authentication without matching path" do
      environment["PATH_INFO"] = "/other"
      expect(middleware.call(environment)).to eq(success)
    end
  end
end
