require_relative '../config/environment'

puts "Verifying Upsert Logic..."

begin
  url = 'http://localhost:3000/api/v1/upsert_test'
  method = 'POST'

  # 1. Create Initial Session
  puts "1. Creating Initial Session..."
  session1 = TestSession.create!(
    url: url,
    http_method: method,
    body: { version: 1 }.to_json
  )
  puts "   Created Session ID: #{session1.id}, Body: #{session1.body}"

  # 2. Simulate Upsert (Find or Initialize)
  puts "2. Simulating Upsert..."
  session2 = TestSession.find_or_initialize_by(url: url, http_method: method)
  session2.body = { version: 2 }.to_json
  session2.save!
  
  puts "   Saved Session ID: #{session2.id}, Body: #{session2.body}"

  # 3. Verify
  if session1.id == session2.id
    puts "   SUCCESS: ID is preserved."
  else
    puts "   FAILURE: ID changed (Duplicate created?)."
    exit 1
  end

  if JSON.parse(session2.body)['version'] == 2
    puts "   SUCCESS: Body updated."
  else
    puts "   FAILURE: Body not updated."
    exit 1
  end

  puts "Verification Passed!"

rescue => e
  puts "Verification Failed: #{e.message}"
  puts e.backtrace
  exit 1
end
