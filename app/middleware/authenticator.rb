# auto_register: false
# frozen_string_literal: true

require "core"
require "rack"

module Terminus
  module Middleware
    # Ensures route paths, if given, are authenticated.
    class Authenticator
      def initialize application, paths: Core::EMPTY_ARRAY
        @application = application
        @paths = paths
      end

      def call environment
        path = Rack::Utils.unescape_path environment["PATH_INFO"].to_s

        if paths.any? { path.start_with? %r(\A/#{it}) }
          authenticate environment
        else
          application.call environment
        end
      end

      private

      attr_reader :application, :paths

      def authenticate environment
        rodauth = environment["rodauth"]

        halted = catch :halt do
          rodauth.require_account
          nil
        end

        halted || application.call(environment)
      end
    end
  end
end
