# frozen_string_literal: true

RSpec.describe Bakong::OpenApi::Resources::Tokens do
  let(:client) { Bakong::OpenApi.client }
  let(:url) { "https://api-bakong.nbc.gov.kh/v1/renew_token" }

  describe "#renew" do
    it "POSTs the email and returns the issued token on responseCode 0" do
      stub_request(:post, url)
        .with(body: { email: "vandysodanheang@gmail.com" }.to_json)
        .to_return(
          status: 200,
          body: {
            responseCode: 0,
            errorCode: nil,
            responseMessage: "Token has been issued",
            data: { token: "eyJhbGciOiJ..." }
          }.to_json
        )

      result = client.tokens.renew(email: "vandysodanheang@gmail.com")
      expect(result).to eq(token: "eyJhbGciOiJ...")
    end

    it "raises EmailServerDownError on errorCode 7" do
      stub_request(:post, url).to_return(
        status: 200,
        body: { responseCode: 1, errorCode: 7, responseMessage: "Email server has been down" }.to_json
      )

      expect { client.tokens.renew(email: "vandysodanheang@gmail.com") }
        .to raise_error(Bakong::OpenApi::EmailServerDownError) { |e|
          expect(e.error_code).to eq(7)
          expect(e.message).to eq("Email server has been down")
        }
    end

    it "raises NotRegisteredError on errorCode 10" do
      stub_request(:post, url).to_return(
        status: 200,
        body: { responseCode: 1, errorCode: 10, responseMessage: "Not registered yet" }.to_json
      )

      expect { client.tokens.renew(email: "stranger@example.com") }
        .to raise_error(Bakong::OpenApi::NotRegisteredError)
    end
  end
end
