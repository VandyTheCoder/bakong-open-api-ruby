# frozen_string_literal: true

module Bakong
  module OpenApi
    # Base class for every error this gem raises. Carries the upstream HTTP
    # status, the Bakong responseCode/errorCode if the API supplied one, and
    # the raw response body for debugging.
    class Error < StandardError
      attr_reader :status, :response_code, :error_code, :response_message, :body

      def initialize(message = nil, status: nil, response_code: nil, error_code: nil, response_message: nil, body: nil)
        @status = status
        @response_code = response_code
        @error_code = error_code
        @response_message = response_message
        @body = body
        super(message || response_message || "Bakong Open API error")
      end
    end

    # HTTP-level failures
    class AuthenticationError < Error; end   # 401
    class TokenExpiredError < Error; end     # 403
    class InvalidRequestError < Error; end   # 4xx
    class NotFoundError < Error; end         # 404
    class RateLimitError < Error; end        # 429
    class ServerError < Error; end           # 5xx
    class ConnectionError < Error; end       # socket timeout / DNS

    # Bakong domain errors — when responseCode != 0 and the failure mode is
    # specific enough to warrant its own class.
    class TransactionNotFoundError < Error; end          # errorCode: 1
    class StaticQrNotSupportedError < Error; end         # errorCode: 2
    class TransactionFailedError < Error; end            # errorCode: 3
    class DeeplinkProviderError < Error; end             # errorCode: 4
    class MissingFieldsError < Error; end                # errorCode: 5
    class UnauthorizedError < Error; end                 # errorCode: 6
    class EmailServerDownError < Error; end              # errorCode: 7
    class EmailAlreadyRegisteredError < Error; end       # errorCode: 8
    class BakongUnreachableError < Error; end            # errorCode: 9
    class NotRegisteredError < Error; end                # errorCode: 10
    class AccountNotFoundError < Error; end              # errorCode: 11
    class AccountInvalidError < Error; end               # errorCode: 12

    # Mapping from Bakong's numeric errorCode (in the response body) to a
    # specific error class. Used by resources that want to translate domain
    # failures into Ruby exceptions instead of returning the raw envelope.
    DOMAIN_ERROR_CLASSES = {
      1  => TransactionNotFoundError,
      2  => StaticQrNotSupportedError,
      3  => TransactionFailedError,
      4  => DeeplinkProviderError,
      5  => MissingFieldsError,
      6  => UnauthorizedError,
      7  => EmailServerDownError,
      8  => EmailAlreadyRegisteredError,
      9  => BakongUnreachableError,
      10 => NotRegisteredError,
      11 => AccountNotFoundError,
      12 => AccountInvalidError
    }.freeze
  end
end
