# frozen_string_literal: true

RSpec.describe Bakong::OpenApi::SourceInfo do
  it "is complete? only when all three fields are present non-empty Strings" do
    expect(described_class.new(app_icon_url: "x", app_name: "y", app_deep_link_callback: "z").complete?)
      .to be(true)
    expect(described_class.new(app_icon_url: nil, app_name: "y", app_deep_link_callback: "z").complete?)
      .to be(false)
    expect(described_class.new(app_icon_url: "", app_name: "y", app_deep_link_callback: "z").complete?)
      .to be(false)
  end

  it "exposes snake_case keys via #to_payload (case helper converts to camel on the wire)" do
    info = described_class.new(app_icon_url: "icon", app_name: "App", app_deep_link_callback: "myapp://")
    expect(info.to_payload).to eq(app_icon_url: "icon", app_name: "App", app_deep_link_callback: "myapp://")
  end
end
