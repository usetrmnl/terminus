# frozen_string_literal: true

module Terminus
  module Contracts
    module Models
      # The import contract.
      class Import < Contract
        params do
          required(:model).filled(:hash) { required(:attachment).filled Schemas::Attachment }
        end

        rule(model: :attachment, &Rules::AttachmentSize)
      end
    end
  end
end
