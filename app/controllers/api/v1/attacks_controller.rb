module Api
  module V1
    class AttacksController < ApplicationController
      def create
        test_session_id = params[:test_session_id] || params[:target_url] # Fallback for now or just use ID

        # If we receive target_url/payload (legacy), we might need to create a session or handle it.
        # But the new UI sends target_url/payload AND we want to support the new flow.
        # Actually, the new UI sends:
        # body: JSON.stringify({
        #   target_url: url, 
        #   payload: JSON.parse(body) 
        # })
        # Wait, I implemented the UI to send target_url/payload in the previous step (TestForm.tsx).
        # But the requirement says: "call the Attack endpoint (/api/v1/attacks) using the returned TestSession ID."
        # So I should update TestForm.tsx to send test_session_id, and update Controller to use it.

        if params[:test_session_id].present?
           AttackJob.perform_later(params[:test_session_id], nil) # Job will fetch session
           render json: { message: "Attack started" }, status: :ok
        elsif params[:target_url].present? && params[:payload].present?
           # Legacy/Direct mode - maybe create a temporary session?
           # For now, let's support the old way if needed, but the Job now EXPECTS a session ID.
           # So we MUST create a session if one isn't provided.
           session = TestSession.create!(
             url: params[:target_url],
             http_method: 'POST', # Default
             body: params[:payload].to_json
           )
           AttackJob.perform_later(session.id, params[:payload])
           render json: { message: "Attack started", test_session_id: session.id }, status: :ok
        else
           render json: { error: "Missing test_session_id or target_url/payload" }, status: :unprocessable_entity
        end
      end

      def dummy_victim
        if rand > 0.7
          render json: { error: "Boom" }, status: 500
        else
          render json: { message: "Survived" }, status: 200
        end
      end

      def dummy_victim_2
        if rand > 0.3
          render json: { error: "Boom" }, status: 500
        else
          render json: { message: "Survived" }, status: 200
        end
      end
    end
  end
end
