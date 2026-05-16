# frozen_string_literal: true

require_relative "open_api/version"
require_relative "open_api/error"
require_relative "open_api/configuration"
require_relative "open_api/connection"
require_relative "open_api/source_info"
require_relative "open_api/client"

module Bakong
  # Unofficial Ruby client for the Bakong Open API (National Bank of Cambodia).
  # This gem is not an official SDK from the NBC — it is implemented against
  # the public API documentation at https://api-bakong.nbc.gov.kh/document.
  module OpenApi
    class << self
      # Convenience constructor: `Bakong::OpenApi.client(token: "...")`.
      def client(**kwargs)
        Client.new(**kwargs)
      end
    end
  end
end
