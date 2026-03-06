class AttackJob < ApplicationJob
  queue_as :default

  def perform(test_session_id, original_payload)
    test_session = TestSession.find(test_session_id)
    
    # Create TestRun
    test_run = test_session.test_runs.create!(
      status_summary: 'Running',
      chaos_level: 'Standard', # Placeholder
      total_attacks: 0,
      failures_count: 0
    )

    begin
      payload_to_use = original_payload || parse_relaxed_json(test_session.body)
    rescue JSON::ParserError => e
      Rails.logger.error "AttackJob JSON Error: #{e.message}"
      test_run.update!(status_summary: "Failed: Invalid JSON Body")
      return
    end
    mutator = PayloadMutator.new(payload_to_use)
    attacks = mutator.generate_attacks
    
    test_run.update(total_attacks: attacks.count)

    failures = 0

    attacks.each do |mutated_payload|
      begin
        start_time = Time.now
        
        # Prepare headers
        headers = { 'Content-Type' => 'application/json' }
        headers.merge!(test_session.headers) if test_session.headers.present?
        headers.merge!(test_session.authorization) if test_session.authorization.present?

        # Prepare params
        query_params = test_session.params || {}

        response = Faraday.new(url: test_session.url, params: query_params).send(test_session.http_method.downcase) do |req|
          req.headers = headers
          req.body = mutated_payload.to_json
        end
        duration = ((Time.now - start_time) * 1000).round # in ms
        status = response.status
      rescue Faraday::ConnectionFailed, Faraday::TimeoutError => e
        duration = ((Time.now - start_time) * 1000).round
        status = 0 # Connection failed
      rescue => e
        duration = ((Time.now - start_time) * 1000).round
        status = 999 # Unknown error
      end

      error_type = (status >= 400 || status == 0) ? "HTTP #{status}" : nil
      failures += 1 if error_type

      # Create AttackLog
      test_run.attack_logs.create!(
        payload_used: mutated_payload,
        status_code: status,
        duration_ms: duration,
        error_type: error_type
      )

      # Broadcast result
      ActionCable.server.broadcast("attack_channel", {
        type: 'result',
        payload: mutated_payload,
        status: status,
        duration: duration,
        test_run_id: test_run.id
      })

      # Throttle
      sleep(0.1)
    end

    # Update TestRun status
    integrity = ((attacks.count - failures).to_f / attacks.count * 100).round(2)
    test_run.update!(
      status_summary: "#{integrity}% Integrity",
      failures_count: failures
    )
  end

  private

  def parse_relaxed_json(json_string)
    return {} if json_string.blank?
    
    begin
      JSON.parse(json_string)
    rescue JSON::ParserError
      # Try to quote unquoted keys: { key: "value" } -> { "key": "value" }
      # This regex looks for word characters followed by a colon, not inside quotes
      relaxed_json = json_string.gsub(/(\w+):/, '"\1":')
      JSON.parse(relaxed_json)
    end
  end
end
