# frozen_string_literal: true

require_relative "base"

module Bakong
  module OpenApi
    module Resources
      # Bakong transaction lookups. Five single-record endpoints + two batch
      # endpoints. Single-record lookups return the transaction Hash on
      # success, `nil` when the API reports errorCode 1 (not found), and
      # raise on any other failure. Batch endpoints return the full array of
      # per-item results so the caller can introspect statuses.
      class Transactions < Base
        # Single transaction by MD5 of the KHQR string.
        def check_by_md5(md5:)
          submit("/v1/check_transaction_by_md5", { md5: md5 }, treat_response_code_1_as: :not_found)
        end

        # Single transaction by 64-char full hash.
        def check_by_hash(hash:)
          submit("/v1/check_transaction_by_hash", { hash: hash }, treat_response_code_1_as: :not_found)
        end

        # Single transaction by 8-char short hash. Requires amount + currency
        # to disambiguate.
        # @param currency [String] "USD" or "KHR"
        def check_by_short_hash(hash:, amount:, currency:)
          submit(
            "/v1/check_transaction_by_short_hash",
            { hash: hash, amount: amount, currency: currency },
            treat_response_code_1_as: :not_found
          )
        end

        # Single transaction by instruction reference (1-35 chars).
        def check_by_instruction_ref(instruction_ref:)
          submit(
            "/v1/check_transaction_by_instruction_ref",
            { instruction_ref: instruction_ref },
            treat_response_code_1_as: :not_found
          )
        end

        # Single transaction by external reference / merchant ID (1-35 chars).
        def check_by_external_ref(external_ref:)
          submit(
            "/v1/check_transaction_by_external_ref",
            { external_ref: external_ref },
            treat_response_code_1_as: :not_found
          )
        end

        # Batch lookup by up to 50 MD5 hashes. Returns the full envelope so
        # callers can iterate per-row statuses (SUCCESS / NOT_FOUND / STATIC_QR).
        # @param md5s [Array<String>]
        # @return [Hash] full snake_cased envelope; the [:data] key is an Array
        def check_by_md5_list(md5s:)
          validate_batch_size!(md5s, "md5s")
          envelope = connection.post("/v1/check_transaction_by_md5_list", body: md5s)
          Helpers::CaseHelper.to_snake(envelope)
        end

        # Batch lookup by up to 50 full hashes. Returns the full envelope so
        # callers can iterate per-row statuses (SUCCESS / NOT_FOUND / FAILED).
        # @param hashes [Array<String>]
        # @return [Hash] full snake_cased envelope; the [:data] key is an Array
        def check_by_hash_list(hashes:)
          validate_batch_size!(hashes, "hashes")
          envelope = connection.post("/v1/check_transaction_by_hash_list", body: hashes)
          Helpers::CaseHelper.to_snake(envelope)
        end

        private

        def validate_batch_size!(array, field_name)
          raise ArgumentError, "#{field_name} must be an Array" unless array.is_a?(Array)
          raise ArgumentError, "#{field_name} cannot be empty" if array.empty?
          raise ArgumentError, "#{field_name} cannot exceed 50 items (got #{array.size})" if array.size > 50
        end
      end
    end
  end
end
