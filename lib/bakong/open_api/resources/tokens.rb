# frozen_string_literal: true

require_relative "base"

module Bakong
  module OpenApi
    module Resources
      # `POST /v1/renew_token` — exchange a registered email address for a
      # short-lived JWT access token. The token is also delivered to the
      # registered inbox; the API returns it inline on success.
      class Tokens < Base
        # @param email [String] registered Bakong developer email (max 30 chars)
        # @return [Hash] { token: "..." }
        # @raise [Bakong::OpenApi::Error] on any non-success responseCode
        def renew(email:)
          submit("/v1/renew_token", { email: email })
        end
      end
    end
  end
end
