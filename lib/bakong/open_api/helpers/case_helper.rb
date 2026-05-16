# frozen_string_literal: true

module Bakong
  module OpenApi
    module Helpers
      # Convert between Ruby's snake_case (used everywhere in this gem's
      # public API) and the Bakong API's camelCase wire format. Recursive on
      # hashes and arrays.
      module CaseHelper
        module_function

        # snake_case symbol/string keys → camelCase symbol keys for requests.
        def to_camel(value)
          case value
          when Hash
            value.each_with_object({}) { |(k, v), out| out[snake_to_camel(k.to_s).to_sym] = to_camel(v) }
          when Array
            value.map { |v| to_camel(v) }
          else
            value
          end
        end

        # camelCase keys → snake_case symbol keys for responses.
        def to_snake(value)
          case value
          when Hash
            value.each_with_object({}) { |(k, v), out| out[camel_to_snake(k.to_s).to_sym] = to_snake(v) }
          when Array
            value.map { |v| to_snake(v) }
          else
            value
          end
        end

        def snake_to_camel(string)
          parts = string.split("_")
          ([parts.first] + parts.drop(1).map(&:capitalize)).join
        end

        def camel_to_snake(string)
          string
            .gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2')
            .gsub(/([a-z\d])([A-Z])/, '\1_\2')
            .downcase
        end
      end
    end
  end
end
