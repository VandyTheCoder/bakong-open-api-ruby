# frozen_string_literal: true

require_relative "../error"
require_relative "../helpers/case_helper"

module Bakong
  module OpenApi
    module Resources
      # Shared behavior for resource modules. Each resource gets a `client`
      # accessor (so `connection` and `config` are reachable) and helpers for
      # turning a Bakong envelope `{responseCode, errorCode, responseMessage, data}`
      # into either snake_cased data or a raised domain-specific Error.
      class Base
        def initialize(client)
          @client = client
        end

        attr_reader :client

        protected

        def connection
          @client.connection
        end

        # Submit a POST and translate the Bakong envelope into either:
        #   - the snake_cased `data` payload on responseCode 0
        #   - a raised domain Error on responseCode 1
        #
        # @param treat_response_code_1_as [nil, :not_found] when :not_found,
        #   responseCode 1 with no specific errorCode mapping returns nil
        #   instead of raising (used by transaction lookups).
        def submit(path, body, treat_response_code_1_as: nil)
          envelope = connection.post(path, body: Helpers::CaseHelper.to_camel(body))
          unwrap(envelope, treat_response_code_1_as: treat_response_code_1_as)
        end

        # Submit and return the full snake_cased envelope without unwrapping.
        # Used by list endpoints whose `data` is an array of mixed-status rows.
        def submit_envelope(path, body)
          envelope = connection.post(path, body: Helpers::CaseHelper.to_camel(body))
          Helpers::CaseHelper.to_snake(envelope)
        end

        def unwrap(envelope, treat_response_code_1_as: nil)
          response_code = envelope[:responseCode] || envelope[:response_code]
          return Helpers::CaseHelper.to_snake(envelope[:data]) if response_code.to_i.zero?

          error_code = envelope[:errorCode] || envelope[:error_code]
          message = envelope[:responseMessage] || envelope[:response_message]
          return nil if treat_response_code_1_as == :not_found && error_code.to_i == 1

          klass = Bakong::OpenApi::DOMAIN_ERROR_CLASSES[error_code.to_i] || Bakong::OpenApi::Error
          raise klass.new(message,
                          response_code: response_code, error_code: error_code,
                          response_message: message, body: envelope)
        end
      end
    end
  end
end
