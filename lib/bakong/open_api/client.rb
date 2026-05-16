# frozen_string_literal: true

require_relative "configuration"
require_relative "connection"
require_relative "resources/tokens"
require_relative "resources/accounts"
require_relative "resources/deeplinks"
require_relative "resources/transactions"

module Bakong
  module OpenApi
    # Primary entry-point. Holds configuration and a Connection. Resource
    # modules (tokens, accounts, deeplinks, transactions) are lazily
    # instantiated on first access.
    class Client
      attr_reader :config, :connection

      def initialize(token: nil, base_url: nil, open_timeout: nil, read_timeout: nil, user_agent: nil)
        @config = Configuration.new
        @config.token = token if token
        @config.base_url = base_url if base_url
        @config.open_timeout = open_timeout if open_timeout
        @config.read_timeout = read_timeout if read_timeout
        @config.user_agent = user_agent if user_agent
        @connection = Connection.new(@config)
      end

      # Mutate the active token after construction (e.g. after renew_token).
      def token=(new_token)
        @config.token = new_token
      end

      def tokens
        @tokens ||= Resources::Tokens.new(self)
      end

      def accounts
        @accounts ||= Resources::Accounts.new(self)
      end

      def deeplinks
        @deeplinks ||= Resources::Deeplinks.new(self)
      end

      def transactions
        @transactions ||= Resources::Transactions.new(self)
      end
    end
  end
end
