# frozen_string_literal: true

module Bakong
  module OpenApi
    # Optional metadata sent alongside a deep-link generation request so the
    # receiving wallet can render the originating app's icon and name.
    SourceInfo = Struct.new(:app_icon_url, :app_name, :app_deep_link_callback, keyword_init: true) do
      def complete?
        [app_icon_url, app_name, app_deep_link_callback].all? { |v| v.is_a?(String) && !v.empty? }
      end

      def to_payload
        {
          app_icon_url: app_icon_url,
          app_name: app_name,
          app_deep_link_callback: app_deep_link_callback
        }
      end
    end
  end
end
