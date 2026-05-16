# frozen_string_literal: true

module Bakong
  module OpenApi
    # Client-wide configuration. Either passed to Client.new explicitly or
    # mutated via Bakong::OpenApi.configure { |c| ... } for a thread-local
    # default singleton.
    class Configuration
      DEFAULT_BASE_URL = "https://api-bakong.nbc.gov.kh"
      DEFAULT_TIMEOUT = 45

      attr_accessor :base_url, :token, :open_timeout, :read_timeout, :user_agent

      def initialize
        @base_url = DEFAULT_BASE_URL
        @open_timeout = DEFAULT_TIMEOUT
        @read_timeout = DEFAULT_TIMEOUT
        @user_agent = "bakong-open-api-ruby/#{Bakong::OpenApi::VERSION}"
      end
    end
  end
end
