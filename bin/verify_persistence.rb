require_relative '../config/environment'

puts "Verifying Persistence Logic..."

begin
  # 1. Create TestSession
  puts "1. Creating TestSession..."
  session = TestSession.create!(
    url: 'http://localhost:3000/api/v1/attacks/dummy_victim',
    http_method: 'POST',
    body: { name: 'test', age: 25 }.to_json
  )
  puts "   Created Session: #{session.title} (ID: #{session.id})"

  # 2. Trigger AttackJob
  puts "2. Triggering AttackJob..."
  AttackJob.perform_now(session.id, JSON.parse(session.body))
  puts "   Job executed."

  # 3. Verify Persistence
  puts "3. Verifying Persistence..."
  run = session.test_runs.last
  puts "   TestRun Status: #{run.status_summary}"
  puts "   Total Attacks: #{run.total_attacks}"
  puts "   Failures: #{run.failures_count}"
  puts "   AttackLogs Count: #{run.attack_logs.count}"

  if run.attack_logs.count > 0
    puts "Verification Passed!"
  else
    puts "Verification Failed: No logs created."
    exit 1
  end

rescue => e
  puts "Verification Failed: #{e.message}"
  puts e.backtrace
  exit 1
end
