# frozen_string_literal: true

require_relative "lib/bakong/open_api/version"

Gem::Specification.new do |spec|
  spec.name          = "bakong-open-api"
  spec.version       = Bakong::OpenApi::VERSION
  spec.authors       = ["Vandy Sodanheang"]
  spec.email         = ["vandysodanheang@gmail.com"]

  spec.summary       = "Unofficial Ruby client for the Bakong Open API (National Bank of Cambodia)."
  spec.description   = <<~DESC
    An unofficial, community-maintained Ruby client for the Bakong Open API
    published by the National Bank of Cambodia. This gem is NOT an official
    SDK from the NBC or any Bakong-affiliated entity — it is implemented
    independently against the public API documentation available at
    https://api-bakong.nbc.gov.kh/document.

    Authenticate, manage tokens, look up Bakong accounts, verify transactions
    by md5/hash/short-hash/external ref/instruction ref, and generate KHQR
    deep links. Zero runtime gem dependencies — uses only the Ruby standard
    library (Net::HTTP).
  DESC
  spec.homepage      = "https://github.com/VandyTheCoder/bakong-open-api-ruby"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.4.1"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["changelog_uri"]   = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "#{spec.homepage}/issues"

  spec.files = Dir.chdir(__dir__) do
    Dir["lib/**/*.rb", "*.md", "LICENSE.txt", "bakong-open-api.gemspec"]
  end
  spec.require_paths = ["lib"]
  spec.bindir        = "exe"
  spec.executables   = []
end
