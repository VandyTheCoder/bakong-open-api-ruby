# frozen_string_literal: true

RSpec.describe Bakong::OpenApi::Resources::Deeplinks do
  let(:client) { Bakong::OpenApi.client(token: "fake-token") }
  let(:url) { "https://api-bakong.nbc.gov.kh/v1/generate_deeplink_by_qr" }

  describe "#generate" do
    it "POSTs the QR and returns the short link" do
      stub_request(:post, url)
        .with(body: { qr: "00020101..." }.to_json)
        .to_return(
          status: 200,
          body: {
            responseCode: 0, errorCode: nil, responseMessage: "Getting deep link successfully",
            data: { shortLink: "https://bakongsit.page.link/abc" }
          }.to_json
        )

      result = client.deeplinks.generate(qr: "00020101...")
      expect(result).to eq(short_link: "https://bakongsit.page.link/abc")
    end

    it "includes sourceInfo (camelCased) when provided" do
      source = Bakong::OpenApi::SourceInfo.new(
        app_icon_url: "https://x/icon.png",
        app_name: "MyApp",
        app_deep_link_callback: "myapp://done"
      )
      stub_request(:post, url)
        .with(body: hash_including(
          "qr" => "00020101...",
          "sourceInfo" => {
            "appIconUrl" => "https://x/icon.png",
            "appName" => "MyApp",
            "appDeepLinkCallback" => "myapp://done"
          }
        ))
        .to_return(
          status: 200,
          body: { responseCode: 0, errorCode: nil, data: { shortLink: "https://bakong.link/xyz" } }.to_json
        )

      result = client.deeplinks.generate(qr: "00020101...", source_info: source)
      expect(result).to eq(short_link: "https://bakong.link/xyz")
    end

    it "raises MissingFieldsError BEFORE the HTTP call when source_info is incomplete" do
      incomplete = Bakong::OpenApi::SourceInfo.new(app_icon_url: nil, app_name: "x", app_deep_link_callback: "y")
      expect { client.deeplinks.generate(qr: "abc", source_info: incomplete) }
        .to raise_error(Bakong::OpenApi::MissingFieldsError) { |e|
          expect(e.error_code).to eq(5)
          expect(e.message).to match(/app_icon_url, app_name, and app_deep_link_callback/)
        }
      expect(WebMock).not_to have_requested(:post, url)
    end

    it "raises DeeplinkProviderError on errorCode 4" do
      stub_request(:post, url).to_return(
        status: 200,
        body: { responseCode: 1, errorCode: 4, responseMessage: "Provider error", data: nil }.to_json
      )

      expect { client.deeplinks.generate(qr: "00020101...") }
        .to raise_error(Bakong::OpenApi::DeeplinkProviderError)
    end
  end
end
