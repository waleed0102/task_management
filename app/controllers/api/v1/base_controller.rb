module Api
  module V1
    class BaseController < ApplicationController
      skip_before_action :verify_authenticity_token
      skip_before_action :authenticate_user! # Skip the parent's authenticate_user!
      before_action :authenticate_api_user!

      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
      rescue_from Pundit::NotAuthorizedError, with: :forbidden

      private

      def authenticate_api_user!
        token = request.headers["Authorization"]&.split(" ")&.last
        if token.present?
          @current_user = User.find_by(authentication_token: token)
          return if @current_user
        end

        # For API requests, return 401 JSON instead of redirecting
        render json: {
          success: false,
          error: {
            code: "UNAUTHORIZED",
            message: "Authentication required",
            details: {}
          }
        }, status: :unauthorized and return
      end

      def current_user
        @current_user || super
      end

      def render_success(data, status: :ok, meta: {})
        render json: {
          success: true,
          data: data,
          meta: meta
        }, status: status
      end

      def render_error(message, status: :unprocessable_content, errors: [])
        render json: {
          success: false,
          error: {
            message: message,
            errors: errors
          }
        }, status: status
      end

      def not_found(exception)
        render_error(exception.message, status: :not_found)
      end

      def unprocessable_entity(exception)
        render_error(exception.message, status: :unprocessable_content, errors: exception.record&.errors&.full_messages || [])
      end

      def forbidden(exception)
        render json: {
          error: {
            code: "UNAUTHORIZED",
            message: "You are not authorized to perform this action",
            details: {}
          }
        }, status: :forbidden
      end

      def pagination_meta(collection)
        {
          current_page: collection.current_page,
          next_page: collection.next_page,
          prev_page: collection.prev_page,
          total_pages: collection.total_pages,
          total_count: collection.total_count
        }
      end
    end
  end
end
