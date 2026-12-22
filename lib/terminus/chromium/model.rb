# frozen_string_literal: true

require "core"

module Terminus
  module Chromium
    # Models the configuration.
    Model = Data.define :default_viewport, :browser_options, :maximums, :environment do
      def initialize default_viewport: Core::EMPTY_HASH,
                     browser_options: Core::EMPTY_HASH,
                     maximums: Core::EMPTY_HASH,
                     environment: ENV
        super
      end

      def merge_options other = Core::EMPTY_HASH
        if environment["CHROME_URL"]
          other.merge(url:)
        else
          other.merge(window_size: default_viewport.values, browser_options:)
        end
      end

      def maximum_renders = maximums.fetch "renders"

      def maximum_recoveries = maximums.fetch "recoveries"

      def url
        host = environment.fetch "CHROME_URL", "http://localhost:3000"
        arguments = CGI.escape(
          {
            "defaultViewport" => default_viewport,
            "args" => build_url_flags
          }.to_json
        )

        "#{host}?launch=#{arguments}"
      end

      private

      def build_url_flags
        browser_options.reduce [] do |all, (key, value)|
          all.append value ? "--#{key}=#{value}" : "--#{key}"
        end
      end
    end
  end
end
