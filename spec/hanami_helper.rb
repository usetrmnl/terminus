# frozen_string_literal: true

ENV["HANAMI_ENV"] = "test"

require "capybara/cuprite"
require "capybara/rspec"
require "capybara/validate_html5"
require "database_cleaner/sequel"
require "hanami/prepare"
require "rack/test"
require "rom-factory"
require "shrine/storage/memory"
require "sidekiq"
require "spec_helper"

using Refinements::Pathname

Factory = ROM::Factory.configure { |config| config.rom = Hanami.app["db.rom"] }
                      .struct_namespace(Terminus::Structs)

Capybara.app = Hanami.app
Capybara.server = :puma, {Silent: true, Threads: "2:2"}
Capybara.javascript_driver = :cuprite
Capybara.save_path = Hanami.app.root.join "tmp/capybara"

unless ENV["CHROME_URL"].nil?
  capybara_host = ENV.fetch "CAPYBARA_HOST", "http://host.docker.internal"

  Capybara.server_host = "0.0.0.0"
  Capybara.server_port = 3001
  Capybara.app_host = "#{capybara_host}:#{Capybara.server_port}"
end

Capybara.register_driver :cuprite do |app|
  configuration = Terminus::Chromium::Loader.new.call
  Capybara::Cuprite::Driver.new app, **configuration.merge_options
end

Sidekiq.testing! :inline

Pathname.require_tree SPEC_ROOT.join("support/factories")

RSpec.configure do |config|
  config.include Capybara::DSL, Capybara::RSpecMatchers, type: :feature
  config.include Rack::Test::Methods, type: :request

  config.define_derived_metadata(file_path: %r(/spec/features/)) { it[:type] = :feature }
  config.define_derived_metadata(file_path: %r(/spec/requests/)) { it[:type] = :request }

  config.include_context "with application dependencies", type: :feature
  config.include_context "with application dependencies", type: :request
  config.include_context "with user statuses", type: :feature
  config.include_context "with user statuses", type: :request
  config.include_context "with login", type: :feature

  databases = proc do
    Hanami.app.with_slices.each_with_object Set.new do |slice, databases|
      next unless slice.key? "db.rom"

      databases.merge slice["db.rom"].gateways.values.map(&:connection)
    end
  end

  config.before :suite do
    Hanami.app.start :htmx
    Hanami.app.start :mini_magick
    Hanami.app.start :sidekiq

    databases.call.each do |db|
      DatabaseCleaner[:sequel, db:].clean_with :truncation, except: %w[schema_migrations]
    end
  end

  config.prepend_before :each, :db do |example|
    databases.call.each do |db|
      DatabaseCleaner[:sequel, db:].strategy = example.metadata[:js] ? :truncation : :transaction
      DatabaseCleaner[:sequel, db:].start
    end
  end

  config.before do
    Hanami.app[:shrine].storages.each_value(&:clear!)
    Sidekiq.redis(&:flushdb)
    Sidekiq::Worker.clear_all
  end

  config.after(:each, :db) { databases.call.each { DatabaseCleaner[:sequel, db: it].clean } }
end
