module Api
  module V1
    class TestSessionsController < ApplicationController
      def index
        test_sessions = TestSession.order(created_at: :desc)
        render json: test_sessions
      end

      def show
        test_session = TestSession.find(params[:id])
        latest_run = test_session.test_runs.order(created_at: :desc).first
        logs = latest_run ? latest_run.attack_logs : []

        render json: {
          session: test_session,
          latest_run: latest_run,
          logs: logs
        }
      end

      def create
        test_session = TestSession.new(test_session_params)

        if test_session.save
          render json: test_session, status: :ok
        else
          render json: { errors: test_session.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        test_session = TestSession.find(params[:id])
        
        if test_session.update(test_session_params)
          render json: test_session, status: :ok
        else
          render json: { errors: test_session.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        test_session = TestSession.find(params[:id])
        test_session.destroy
        head :no_content
      end

      def clear_logs
        test_session = TestSession.find(params[:id])
        test_session.test_runs.destroy_all
        head :no_content
      end

      private

      def test_session_params
        params.require(:test_session).permit(:title, :http_method, :url, :body, headers: {}, params: {}, authorization: {})
      end
    end
  end
end
