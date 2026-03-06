require_relative '../config/environment'

puts "Verifying Live Wire Configuration..."

begin
  puts "1. Enqueuing TestBroadcastJob..."
  TestBroadcastJob.perform_later("Hello from verification script!")
  puts "   Enqueued successfully."

  puts "2. Performing TestBroadcastJob immediately..."
  TestBroadcastJob.perform_now("Hello immediately!")
  puts "   Performed successfully."

  puts "Verification passed!"
rescue => e
  puts "Verification failed: #{e.message}"
  puts e.backtrace
  exit 1
end
