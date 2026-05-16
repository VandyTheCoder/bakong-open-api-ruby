# frozen_string_literal: true

RSpec.describe Bakong::OpenApi::Resources::Transactions do
  let(:client) { Bakong::OpenApi.client(token: "fake-token") }

  def success_envelope(extra = {})
    {
      responseCode: 0, errorCode: nil, responseMessage: "Getting transaction successfully.",
      data: {
        hash: "e40a...",
        fromAccountId: "developer@cmcb",
        toAccountId: "developer@devb",
        currency: "USD",
        amount: 1.0,
        description: "",
        createdDateMs: 1_605_774_370_608.0,
        acknowledgedDateMs: 1_605_774_422_421.0
      }.merge(extra)
    }
  end

  def not_found_envelope
    { responseCode: 1, errorCode: 1, responseMessage: "Transaction could not be found.", data: nil }
  end

  describe "#check_by_md5" do
    let(:url) { "https://api-bakong.nbc.gov.kh/v1/check_transaction_by_md5" }

    it "returns the snake_cased transaction on success" do
      stub_request(:post, url)
        .with(body: { md5: "d60f3db96913029a2af979a1662c1e72" }.to_json)
        .to_return(status: 200, body: success_envelope.to_json)

      result = client.transactions.check_by_md5(md5: "d60f3db96913029a2af979a1662c1e72")
      expect(result[:from_account_id]).to eq("developer@cmcb")
      expect(result[:to_account_id]).to eq("developer@devb")
      expect(result[:created_date_ms]).to eq(1_605_774_370_608.0)
    end

    it "returns nil on errorCode 1 (not found)" do
      stub_request(:post, url).to_return(status: 200, body: not_found_envelope.to_json)
      expect(client.transactions.check_by_md5(md5: "absent")).to be_nil
    end

    it "raises TransactionFailedError on errorCode 3" do
      stub_request(:post, url).to_return(
        status: 200,
        body: { responseCode: 1, errorCode: 3, responseMessage: "Transaction failed." }.to_json
      )
      expect { client.transactions.check_by_md5(md5: "x") }
        .to raise_error(Bakong::OpenApi::TransactionFailedError)
    end
  end

  describe "#check_by_hash" do
    let(:url) { "https://api-bakong.nbc.gov.kh/v1/check_transaction_by_hash" }

    it "POSTs { hash: ... } and decodes optional tracking fields" do
      stub_request(:post, url)
        .with(body: { hash: "abc" }.to_json)
        .to_return(
          status: 200,
          body: success_envelope(
            trackingStatus: "RECEIVE_AT_RECEIVER_BANK",
            receiverBank: "Dev Bank",
            receiverBankAccount: "8*******123"
          ).to_json
        )

      result = client.transactions.check_by_hash(hash: "abc")
      expect(result[:tracking_status]).to eq("RECEIVE_AT_RECEIVER_BANK")
      expect(result[:receiver_bank]).to eq("Dev Bank")
      expect(result[:receiver_bank_account]).to eq("8*******123")
    end
  end

  describe "#check_by_short_hash" do
    let(:url) { "https://api-bakong.nbc.gov.kh/v1/check_transaction_by_short_hash" }

    it "POSTs hash + amount + currency in a single request" do
      stub_request(:post, url)
        .with(body: { hash: "8465d722", amount: 1.0, currency: "USD" }.to_json)
        .to_return(status: 200, body: success_envelope.to_json)

      result = client.transactions.check_by_short_hash(hash: "8465d722", amount: 1.0, currency: "USD")
      expect(result[:currency]).to eq("USD")
    end
  end

  describe "#check_by_instruction_ref" do
    let(:url) { "https://api-bakong.nbc.gov.kh/v1/check_transaction_by_instruction_ref" }

    it "snake_cases instruction_ref to instructionRef on the wire" do
      stub_request(:post, url)
        .with(body: { instructionRef: "00001234" }.to_json)
        .to_return(status: 200, body: success_envelope.to_json)

      expect(client.transactions.check_by_instruction_ref(instruction_ref: "00001234")).to be_a(Hash)
    end
  end

  describe "#check_by_external_ref" do
    let(:url) { "https://api-bakong.nbc.gov.kh/v1/check_transaction_by_external_ref" }

    it "snake_cases external_ref to externalRef on the wire" do
      stub_request(:post, url)
        .with(body: { externalRef: "DEV123456ZTH" }.to_json)
        .to_return(status: 200, body: success_envelope.to_json)

      expect(client.transactions.check_by_external_ref(external_ref: "DEV123456ZTH")).to be_a(Hash)
    end
  end

  describe "#check_by_md5_list" do
    let(:url) { "https://api-bakong.nbc.gov.kh/v1/check_transaction_by_md5_list" }

    it "POSTs the array as the JSON body and returns the full snake_cased envelope" do
      list = %w[0dbe08d3829a8b6b59844e51aa38a4e2 7b0e5c36486d7155eb3ee94997fe9bfb]
      stub_request(:post, url)
        .with(body: list.to_json)
        .to_return(
          status: 200,
          body: {
            responseCode: 0,
            errorCode: nil,
            responseMessage: "Getting transaction data successfully.",
            data: [
              { md5: list[0], status: "NOT_FOUND", message: "n/f", data: nil },
              { md5: list[1], status: "SUCCESS", message: "ok",
                data: { fromAccountId: "a@b", toAccountId: "c@d", currency: "USD", amount: 1.0,
                        description: "", createdDateMs: 1, acknowledgedDateMs: 2 } }
            ]
          }.to_json
        )

      result = client.transactions.check_by_md5_list(md5s: list)
      expect(result[:response_code]).to eq(0)
      expect(result[:data].first[:status]).to eq("NOT_FOUND")
      expect(result[:data].last[:data][:from_account_id]).to eq("a@b")
    end

    it "rejects empty arrays before HTTP" do
      expect { client.transactions.check_by_md5_list(md5s: []) }
        .to raise_error(ArgumentError, /cannot be empty/)
    end

    it "rejects > 50 items before HTTP" do
      expect { client.transactions.check_by_md5_list(md5s: Array.new(51, "x")) }
        .to raise_error(ArgumentError, /cannot exceed 50/)
    end

    it "rejects non-Array input" do
      expect { client.transactions.check_by_md5_list(md5s: "single") }
        .to raise_error(ArgumentError, /must be an Array/)
    end
  end

  describe "#check_by_hash_list" do
    let(:url) { "https://api-bakong.nbc.gov.kh/v1/check_transaction_by_hash_list" }

    it "POSTs the array and surfaces per-row statuses (SUCCESS / NOT_FOUND / FAILED)" do
      list = %w[hash_a hash_b hash_c]
      stub_request(:post, url)
        .with(body: list.to_json)
        .to_return(
          status: 200,
          body: {
            responseCode: 0,
            errorCode: nil,
            responseMessage: "ok",
            data: [
              { hash: "hash_a", status: "NOT_FOUND", message: "n/f", data: nil },
              { hash: "hash_b", status: "FAILED", message: "fail", data: nil },
              { hash: "hash_c", status: "SUCCESS", message: "ok",
                data: { fromAccountId: "x@y", toAccountId: "z@w", currency: "KHR", amount: 168.0,
                        description: "", createdDateMs: 1, acknowledgedDateMs: 2 } }
            ]
          }.to_json
        )

      result = client.transactions.check_by_hash_list(hashes: list)
      expect(result[:data].map { |r| r[:status] }).to eq(%w[NOT_FOUND FAILED SUCCESS])
      expect(result[:data].last[:data][:amount]).to eq(168.0)
    end
  end
end
