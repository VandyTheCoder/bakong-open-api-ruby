# frozen_string_literal: true

RSpec.describe Bakong::OpenApi::Resources::Accounts do
  let(:client) { Bakong::OpenApi.client(token: "fake-token") }
  let(:url) { "https://api-bakong.nbc.gov.kh/v1/check_bakong_account" }

  describe "#exists?" do
    it "returns true when responseCode is 0" do
      stub_request(:post, url)
        .with(
          body: { accountId: "vandy@aclb" }.to_json,
          headers: { "Authorization" => "Bearer fake-token" }
        )
        .to_return(
          status: 200,
          body: { responseCode: 0, errorCode: nil, responseMessage: "Account ID exists", data: nil }.to_json
        )

      expect(client.accounts.exists?(account_id: "vandy@aclb")).to be(true)
    end

    it "returns false when errorCode is 11 (account not found)" do
      stub_request(:post, url).to_return(
        status: 200,
        body: { responseCode: 1, errorCode: 11, responseMessage: "Account ID not found", data: nil }.to_json
      )

      expect(client.accounts.exists?(account_id: "ghost@nowhere")).to be(false)
    end

    it "raises AccountInvalidError when errorCode is 12" do
      stub_request(:post, url).to_return(
        status: 200,
        body: { responseCode: 1, errorCode: 12, responseMessage: "Account ID is invalid", data: nil }.to_json
      )

      expect { client.accounts.exists?(account_id: "no_at_sign") }
        .to raise_error(Bakong::OpenApi::AccountInvalidError) { |e|
          expect(e.error_code).to eq(12)
        }
    end

    it "raises UnauthorizedError on errorCode 6" do
      stub_request(:post, url).to_return(
        status: 200,
        body: { responseCode: 1, errorCode: 6, responseMessage: "Unauthorized", data: nil }.to_json
      )

      expect { client.accounts.exists?(account_id: "vandy@aclb") }
        .to raise_error(Bakong::OpenApi::UnauthorizedError)
    end
  end
end
