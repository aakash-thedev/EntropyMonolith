require 'json'

def parse_relaxed_json(json_string)
  return {} if json_string.nil? || json_string.strip.empty?
  
  begin
    JSON.parse(json_string)
  rescue JSON::ParserError
    puts "Standard parse failed. Trying relaxed..."
    relaxed_json = json_string.gsub(/(\w+):/, '"\1":')
    puts "Relaxed string: #{relaxed_json}"
    JSON.parse(relaxed_json)
  end
end

input = "{name: }"
puts "Input: #{input}"
begin
  result = parse_relaxed_json(input)
  puts "Result: #{result.inspect}"
rescue => e
  puts "Caught Error: #{e.class} - #{e.message}"
end
