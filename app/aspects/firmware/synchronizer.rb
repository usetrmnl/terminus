# frozen_string_literal: true

require "initable"
require "refinements/array"

module Terminus
  module Aspects
    module Firmware
      # A firmware attachment synchronizer with Core server.
      class Synchronizer
        include Deps[
          :trmnl_api,
          :logger,
          "aspects.downloader",
          "aspects.firmware.creator",
          repository: "repositories.firmware",
          model_repository: "repositories.model"
        ]
        include Initable[struct: Structs::Firmware, records: [], errors: []]
        include Dry::Monads[:result]

        using Refinements::Array

        def call
          fetch

          if errors.empty?
            Success records
          else
            log_errors
            Failure errors
          end
        end

        private

        def fetch
          records.clear
          errors.clear

          case trmnl_api.firmware
            in Success(*models) then models.each { find_or_create it }
            in Failure(failures) then errors.append failures
          end
        end

        def find_or_create record
          model = model_repository.find_by name: record.model_name
          firmware = repository.find_by(name: model.name, version: record.version) if model

          if firmware
            records.append firmware
          else
            download record, model
          end
        end

        def download record, model
          case downloader.call record.uri
            in Success(response) then records.append attach(response, record.version, model)
            in Failure(error) then errors.append error
          end
        end

        def attach response, version, model
          struct.new.then do |instance|
            instance.upload StringIO.new(response), metadata: {"filename" => "#{version}.bin"}
            instance.valid? ? create(version, instance, model) : errors.concat(instance.errors)
          end
        end

        def create version, struct, model
          repository.create_with_models(
            {version:, attachment_data: struct.attachment_attributes},
            [model.id]
          )
        end

        def log_errors = errors.each { |message| logger.error { message } }
      end
    end
  end
end
