require_relative '../config/environment'

puts "Verifying Relaxed JSON Handling..."

def verify_parsing(json_input, expected_status_fragment)
  puts "\nTesting Input: #{json_input}"
  
  session = TestSession.find_or_create_by!(
    url: 'http://localhost:3000/api/v1/attacks/dummy_victim',
    http_method: 'POST'
  )
  session.update!(body: json_input)
  
  # Ensure clean slate
  session.test_runs.destroy_all
  
  AttackJob.perform_now(session.id, nil)
  
  run = session.test_runs.reload.last
  puts "   Status: #{run.status_summary}"
  
  if run.status_summary.include?(expected_status_fragment)
    puts "   PASS"
  else
    puts "   FAIL (Expected '#{expected_status_fragment}')"
    exit 1
  end
end

# 1. Standard JSON
verify_parsing('{"name": "Standard"}', "Integrity")

# 2. Relaxed JSON (Unquoted keys)
verify_parsing('{name: "Relaxed"}', "Integrity")

# 3. Invalid JSON (Truly broken)
verify_parsing('{name: }', "Failed: Invalid JSON Body")

puts "\nAll Verification Tests Passed!"
