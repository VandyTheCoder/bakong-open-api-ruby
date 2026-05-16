# frozen_string_literal: true

require "net/http"
require "uri"
require "json"

require_relative "error"

module Bakong
  module OpenApi
    # Net::HTTP-based HTTP transport. Knows nothing about Bakong domain
    # semantics — just turns (method, path, body) into a parsed Hash or raises
    # a Bakong::OpenApi::Error.
    class Connection
      def initialize(config)
        @config = config
      end

      def get(path, params: nil, headers: {})
        request(:get, path, params: params, headers: headers)
      end

      def post(path, body: nil, headers: {})
        request(:post, path, body: body, headers: headers)
      end

      private

      def request(method, path, body: nil, params: nil, headers: {})
        uri = build_uri(path, params)
        http = build_http(uri)
        req = build_request(method, uri, body, headers)

        response = http.request(req)
        handle(response)
      rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, Errno::ECONNREFUSED, Errno::EHOSTUNREACH => e
        raise ConnectionError.new("Bakong Open API unreachable: #{e.class}: #{e.message}")
      end

      def build_uri(path, params)
        uri = URI.parse(@config.base_url)
        uri.path = path.start_with?("/") ? path : "/#{path}"
        uri.query = URI.encode_www_form(params) if params && !params.empty?
        uri
      end

      def build_http(uri)
        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = (uri.scheme == "https")
        http.open_timeout = @config.open_timeout
        http.read_timeout = @config.read_timeout
        http
      end

      def build_request(method, uri, body, headers)
        klass = method == :post ? Net::HTTP::Post : Net::HTTP::Get
        req = klass.new(uri.request_uri)
        req["Content-Type"] = "application/json"
        req["Accept"] = "application/json"
        req["User-Agent"] = @config.user_agent
        req["Authorization"] = "Bearer #{@config.token}" if @config.token
        headers.each { |k, v| req[k] = v }
        req.body = JSON.generate(body) if body
        req
      end

      def handle(response)
        body = parse(response.body)

        case response.code.to_i
        when 200..299
          body
        when 401
          raise AuthenticationError.new("authentication required", status: 401, body: body)
        when 403
          raise TokenExpiredError.new("token expired or insufficient scope", status: 403, body: body)
        when 404
          raise NotFoundError.new("resource not found", status: 404, body: body)
        when 429
          raise RateLimitError.new("rate limit exceeded", status: 429, body: body)
        when 400..499
          raise InvalidRequestError.new(error_message(body, "invalid request"), status: response.code.to_i, body: body)
        when 500..599
          raise ServerError.new(error_message(body, "Bakong server error"), status: response.code.to_i, body: body)
        else
          raise Error.new("unexpected HTTP #{response.code}", status: response.code.to_i, body: body)
        end
      end

      def parse(body)
        return {} if body.nil? || body.empty?

        JSON.parse(body, symbolize_names: true)
      rescue JSON::ParserError
        { raw: body }
      end

      def error_message(body, fallback)
        return fallback unless body.is_a?(Hash)

        body[:message] || body[:errorMessage] || body[:error] || fallback
      end
    end
  end
end
