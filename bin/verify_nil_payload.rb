require_relative '../config/environment'

puts "Verifying Nil Payload Fix..."

begin
  # 1. Create TestSession
  puts "1. Creating TestSession..."
  session = TestSession.find_or_create_by!(
    url: 'http://localhost:3000/api/v1/attacks/dummy_victim',
    http_method: 'POST'
  ) do |s|
    s.body = { name: 'test', age: 25 }.to_json
  end
  puts "   Created Session: #{session.title} (ID: #{session.id})"

  # 2. Trigger AttackJob with NIL payload
  puts "2. Triggering AttackJob with NIL payload..."
  AttackJob.perform_now(session.id, nil)
  puts "   Job executed successfully."

  # 3. Verify Persistence
  puts "3. Verifying Persistence..."
  run = session.test_runs.last
  puts "   TestRun Status: #{run.status_summary}"
  puts "   Total Attacks: #{run.total_attacks}"
  
  if run.total_attacks > 0
    puts "Verification Passed! Attacks were generated from session body."
  else
    puts "Verification Failed: No attacks generated."
    exit 1
  end

rescue => e
  puts "Verification Failed: #{e.message}"
  puts e.backtrace
  exit 1
end
