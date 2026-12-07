# frozen_string_literal: true

require "dry/monads"

module Terminus
  module Aspects
    module Screens
      module Upserters
        # Creates screen record with image attachment from HTML content.
        class HTML
          include Deps["aspects.screens.builder", repository: "repositories.screen"]
          include Dry::Monads[:result]

          def call mold
            Pathname.mktmpdir do |root|
              builder.call(mold, root).fmap { repository.upsert_with_image it.output_path, it }
            end
          end
        end
      end
    end
  end
end
