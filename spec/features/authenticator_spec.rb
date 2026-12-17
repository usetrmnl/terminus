# frozen_string_literal: true

require "hanami_helper"
require "http"

RSpec.describe "Uploads", :db do
  it "requires login before visiting preview path" do
    visit "/logout"
    click_button "Logout"
    visit "/preview/1"

    expect(page).to have_text "Please log in to continue."
  end

  it "views Sidekiq UI when logged in" do
    visit "/sidekiq"
    expect(page).to have_text "Sidekiq"
  end

  it "requires login before visiting Sidekiq UI" do
    visit "/logout"
    click_button "Logout"
    visit "/sidekiq"

    expect(page).to have_text "Please log in to continue."
  end
end
