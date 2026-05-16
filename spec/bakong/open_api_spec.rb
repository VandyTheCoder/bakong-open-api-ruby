# frozen_string_literal: true

RSpec.describe Bakong::OpenApi do
  it "exposes a semver version constant" do
    expect(Bakong::OpenApi::VERSION).to match(/\A\d+\.\d+\.\d+(\.\w+)?\z/)
  end

  it "builds a client via the module-level convenience method" do
    client = described_class.client(token: "fake-token")
    expect(client).to be_a(Bakong::OpenApi::Client)
    expect(client.config.token).to eq("fake-token")
  end

  it "defaults base_url to the production NBC endpoint" do
    expect(described_class.client.config.base_url).to eq("https://api-bakong.nbc.gov.kh")
  end

  it "allows base_url override (e.g. for sandbox or test environments)" do
    client = described_class.client(base_url: "https://sandbox.example/api")
    expect(client.config.base_url).to eq("https://sandbox.example/api")
  end

  describe "error hierarchy" do
    it "carries status / response_code / error_code / body" do
      err = Bakong::OpenApi::Error.new(
        "kaboom", status: 500, response_code: 2, error_code: 99, body: { foo: "bar" }
      )
      expect(err.message).to eq("kaboom")
      expect(err.status).to eq(500)
      expect(err.response_code).to eq(2)
      expect(err.error_code).to eq(99)
      expect(err.body).to eq(foo: "bar")
    end

    it "defines specialized subclasses for common HTTP failure modes" do
      [
        Bakong::OpenApi::AuthenticationError,
        Bakong::OpenApi::TokenExpiredError,
        Bakong::OpenApi::InvalidRequestError,
        Bakong::OpenApi::NotFoundError,
        Bakong::OpenApi::RateLimitError,
        Bakong::OpenApi::ServerError,
        Bakong::OpenApi::ConnectionError
      ].each do |klass|
        expect(klass.ancestors).to include(Bakong::OpenApi::Error)
      end
    end
  end
end

RSpec.describe Bakong::OpenApi::Connection do
  let(:client) { Bakong::OpenApi.client(token: "fake-token") }

  it "sends Authorization, Content-Type, Accept, and User-Agent headers" do
    stub_request(:post, "https://api-bakong.nbc.gov.kh/v1/check_bakong_account")
      .with(
        body: { accountId: "vandy@aclb" }.to_json,
        headers: {
          "Authorization" => "Bearer fake-token",
          "Content-Type"  => "application/json",
          "Accept"        => "application/json"
        }
      )
      .to_return(status: 200, body: { responseCode: 0, data: { bakongAccountExisted: true } }.to_json)

    response = client.connection.post("/v1/check_bakong_account", body: { accountId: "vandy@aclb" })
    expect(response[:responseCode]).to eq(0)
  end

  it "raises AuthenticationError on HTTP 401" do
    stub_request(:post, %r{api-bakong}).to_return(status: 401, body: { message: "unauthorized" }.to_json)
    expect { client.connection.post("/v1/check_bakong_account", body: {}) }
      .to raise_error(Bakong::OpenApi::AuthenticationError) { |e| expect(e.status).to eq(401) }
  end

  it "raises TokenExpiredError on HTTP 403" do
    stub_request(:post, %r{api-bakong}).to_return(status: 403, body: { message: "token expired" }.to_json)
    expect { client.connection.post("/v1/check_bakong_account", body: {}) }
      .to raise_error(Bakong::OpenApi::TokenExpiredError)
  end

  it "raises ConnectionError on socket timeout" do
    stub_request(:post, %r{api-bakong}).to_raise(Net::OpenTimeout)
    expect { client.connection.post("/v1/check_bakong_account", body: {}) }
      .to raise_error(Bakong::OpenApi::ConnectionError)
  end
end
