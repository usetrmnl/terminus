# frozen_string_literal: true

require "dry/monads"
require "inspectable"

module Terminus
  module Aspects
    module Screens
      # Saves web page as screenshot.
      class Shoter
        include Deps[:chromium, "aspects.sanitizer"]
        include Dry::Monads[:result]
        include Inspectable[sanitizer: :type]

        def call content, output_path, **viewport
          render(content, output_path, viewport).fmap { output_path }
        end

        def render content, output_path, viewport
          chromium.call do |page|
            page.content = sanitizer.call content
            page.set_viewport(**viewport)
            page.network.wait_idle interval: 5
            page.screenshot path: output_path.to_s
          end
        end
      end
    end
  end
end
