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
          (request.request_parameters.keys + request.path_parameters.keys).each do |key|
            query_params.delete(key)
            query_params.delete(key.to_s)
          end
        }
      }
    end
end
