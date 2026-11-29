# frozen_string_literal: true

module Terminus
  module Aspects
    module Screens
      # Defines the blueprint in which to create a screen.
      Mold = Data.define(
        :model_id,
        :device_id,
        :extension_id,
        :template_id,
        :name,
        :label,
        :kind,
        :mode,
        :content,
        :mime_type,
        :bit_depth,
        :palette_name,
        :colors,
        :color_codes,
        :grays,
        :rotation,
        :offset_x,
        :offset_y,
        :width,
        :height,
        :input_path,
        :output_path
      ) do
        def initialize(**)
          super(**members.to_h { [it, nil] }, kind: "general", **)
        end

        def color? = dither? && Array(color_codes).any?

        def crop = "#{dimensions}+#{offset_x}+#{offset_y}"

        def cropable? = !offset_x.zero? || !offset_y.zero?

        def dither? = mode == "dither"

        def dimensions = "#{width}x#{height}"

        def file_name = %(#{name}.#{mime_type.split("/").last})

        def file_type = mime_type.split("/").last.then { it.match?(/bmp/i) ? "bmp3" : it }

        def image? = mime_type.start_with? "image"

        def image_attributes
          {model_id:, device_id:, extension_id:, template_id:, label:, name:, kind:}
        end

        def log_attributes = to_h.merge content: "<redacted>"

        def lossless? = palette_name.match?(/12bit|24bit/)

        def rotatable? = !rotation.zero?

        def viewport = rotation.abs == 90 ? {width: height, height: width} : {width:, height:}
      end
    end
  end
end
