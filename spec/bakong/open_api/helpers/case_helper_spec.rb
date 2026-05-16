# frozen_string_literal: true

RSpec.describe Bakong::OpenApi::Helpers::CaseHelper do
  describe ".snake_to_camel" do
    it "leaves single-word identifiers untouched" do
      expect(described_class.snake_to_camel("hash")).to eq("hash")
      expect(described_class.snake_to_camel("qr")).to eq("qr")
    end

    it "capitalizes all parts after the first" do
      expect(described_class.snake_to_camel("from_account_id")).to eq("fromAccountId")
      expect(described_class.snake_to_camel("merchant_name_alternate_language"))
        .to eq("merchantNameAlternateLanguage")
    end
  end

  describe ".camel_to_snake" do
    it "leaves single-word identifiers untouched" do
      expect(described_class.camel_to_snake("hash")).to eq("hash")
    end

    it "inserts underscores at lowercase→uppercase boundaries" do
      expect(described_class.camel_to_snake("fromAccountId")).to eq("from_account_id")
      expect(described_class.camel_to_snake("appDeepLinkCallback")).to eq("app_deep_link_callback")
      expect(described_class.camel_to_snake("trackingStatus")).to eq("tracking_status")
    end

    it "handles digits adjacent to letters" do
      expect(described_class.camel_to_snake("createdDateMs")).to eq("created_date_ms")
    end
  end

  describe ".to_camel + .to_snake" do
    let(:snake_input) do
      {
        qr: "00020101...",
        source_info: {
          app_icon_url: "https://x/icon.png",
          app_name: "MyApp",
          app_deep_link_callback: "myapp://"
        }
      }
    end

    it "recursively converts hash keys snake → camel" do
      camel = described_class.to_camel(snake_input)
      expect(camel).to eq(
        qr: "00020101...",
        sourceInfo: {
          appIconUrl: "https://x/icon.png",
          appName: "MyApp",
          appDeepLinkCallback: "myapp://"
        }
      )
    end

    it "round-trips snake → camel → snake without loss" do
      camel = described_class.to_camel(snake_input)
      back = described_class.to_snake(camel)
      expect(back).to eq(snake_input)
    end

    it "recurses into arrays" do
      input = [{ from_account_id: "a" }, { to_account_id: "b" }]
      expect(described_class.to_camel(input)).to eq([{ fromAccountId: "a" }, { toAccountId: "b" }])
    end

    it "passes scalars through unchanged" do
      expect(described_class.to_camel("hello")).to eq("hello")
      expect(described_class.to_snake(42)).to eq(42)
      expect(described_class.to_camel(nil)).to be_nil
    end
  end
end
