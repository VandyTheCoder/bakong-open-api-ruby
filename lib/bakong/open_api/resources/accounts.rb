# frozen_string_literal: true

require_relative "base"

module Bakong
  module OpenApi
    module Resources
      # `POST /v1/check_bakong_account` — check whether a Bakong account ID
      # (e.g. "user@bank") exists. The API returns responseCode 0 when the
      # account exists, 1 + errorCode 11 when it does not. This wrapper
      # collapses that into a Ruby boolean.
      class Accounts < Base
        # @param account_id [String] Bakong account ID, e.g. "vandy@aclb"
        # @return [Boolean] true if the account exists, false if not
        # @raise [Bakong::OpenApi::AccountInvalidError] when errorCode 12
        # @raise [Bakong::OpenApi::Error] on other failures
        def exists?(account_id:)
          envelope = connection.post(
            "/v1/check_bakong_account",
            body: { accountId: account_id }
          )
          response_code = envelope[:responseCode] || envelope[:response_code]
          error_code = envelope[:errorCode] || envelope[:error_code]
          message = envelope[:responseMessage] || envelope[:response_message]

          return true  if response_code.to_i.zero?
          return false if error_code.to_i == 11 # explicitly NOT_FOUND

          klass = Bakong::OpenApi::DOMAIN_ERROR_CLASSES[error_code.to_i] || Bakong::OpenApi::Error
          raise klass.new(message,
                          response_code: response_code, error_code: error_code,
                          response_message: message, body: envelope)
        end
      end
    end
  end
end
