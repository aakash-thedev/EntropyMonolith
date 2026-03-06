require_relative '../config/environment'

puts "Verifying Invalid JSON Handling..."

begin
  # 1. Create TestSession with INVALID JSON body
  puts "1. Creating TestSession with INVALID JSON..."
  session = TestSession.find_or_create_by!(
    url: 'http://localhost:3000/api/v1/attacks/dummy_victim',
    http_method: 'POST'
  ) do |s|
    s.body = "{ name: 'test' }" # Invalid JSON (JS object syntax)
  end
  puts "   Created Session: #{session.title} (ID: #{session.id})"

  # 2. Trigger AttackJob
  puts "2. Triggering AttackJob..."
  AttackJob.perform_now(session.id, nil)
  puts "   Job executed."

  # 3. Verify TestRun Status
  puts "3. Verifying TestRun Status..."
  run = session.test_runs.last
  puts "   TestRun Status: #{run.status_summary}"
  
  if run.status_summary.include?("Failed: Invalid JSON Body")
    puts "Verification Passed! Job handled invalid JSON gracefully."
  else
    puts "Verification Failed: Job did not report failure correctly."
    exit 1
  end

rescue => e
  puts "Verification Failed: #{e.message}"
  puts e.backtrace
  exit 1
end
