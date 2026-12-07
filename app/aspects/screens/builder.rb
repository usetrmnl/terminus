# frozen_string_literal: true

require "dry/monads"

module Terminus
  module Aspects
    module Screens
      # Builds a screen from HTML content.
      class Builder
        include Deps["aspects.screens.shoter", "aspects.screens.converter"]
        include Dry::Monads[:result]

        def call mold, root
          mold.with(output_path: root.join(mold.file_name))
              .then { screenshot it, root }
              .bind { converter.call it }
        end

        private

        def screenshot mold, root
          shoter.call(mold.content, root.join("input.png"), **mold.viewport)
                .fmap { |path| mold.with input_path: path }
        end
      end
    end
  end
end
