# auto_register: false
# frozen_string_literal: true

module Terminus
  module Serializers
    # A serializer of specific keys.
    class Model
      KEYS = %i[
        default_palette_id
        id
        name
        label
        description
        kind
        mime_type
        colors
        bit_depth
        rotation
        offset_x
        offset_y
        scale_factor
        css
        width
        height
        created_at
        updated_at
      ].freeze

      def initialize record, keys: KEYS, transformer: Transformers::Time
        @record = record
        @keys = keys
        @transformer = transformer
      end

      def to_h
        attributes = record.to_h.slice(*keys)
        attributes.transform_values!(&transformer)
        attributes
      end

      private

      attr_reader :record, :keys, :transformer
    end
  end
end
