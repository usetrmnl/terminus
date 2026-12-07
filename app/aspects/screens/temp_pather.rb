# frozen_string_literal: true

require "dry/monads"
require "inspectable"

module Terminus
  module Aspects
    module Screens
      # Saves content as image to temporary file path for optional processing.
      class TempPather
        include Deps["aspects.sanitizer", "aspects.screens.shoter", "aspects.screens.converter"]
        include Dry::Monads[:result]
        include Inspectable[sanitizer: :type]

        def call(mold, &) = Pathname.mktmpdir { process mold, it, & }

        private

        def process mold, directory
          mold.with(output_path: directory.join(mold.file_name))
              .then { capture_input it, directory }
              .bind { converter.call it }
              .bind do |updated_mold|
                path = updated_mold.output_path
                block_given? ? yield(path) : path
              end
        end

        def capture_input mold, directory
          content = sanitizer.call mold.content

          shoter.call(content, directory.join("input.png"), **mold.viewport)
                .fmap { |path| mold.with input_path: path }
        end
      end
    end
  end
end
