class ApplicationController < ActionController::Base
  include Pagy::Method

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  private

    def pagy_index_options(path)
      {
        limit: 10,
        path: path,
        querify: lambda { |query_params|
          query_params.select! { |key, _value| %w[page q].include?(key.to_s) }
        }
      }
    end
end
