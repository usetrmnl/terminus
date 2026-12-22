# auto_register: false
# frozen_string_literal: true

module Terminus
  module Schemas
    module Extensions
      module Exchanges
        # The upsert schema.
        Upsert = Dry::Schema.Params do
          optional(:headers).maybe :hash
          optional(:verb).filled :string
          required(:template).filled :string
          optional(:body).maybe :hash

          after(:value_coercer, &Coercers::JSONToHash.curry[:headers])
          after(:value_coercer, &Coercers::JSONToHash.curry[:body])
        end
      end
    end
  end
end
