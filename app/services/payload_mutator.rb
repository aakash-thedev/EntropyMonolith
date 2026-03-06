class PayloadMutator
  def initialize(original_payload)
    @original_payload = original_payload || {}
  end

  def generate_attacks
    mutated_payloads = []

    @original_payload.each do |key, value|
      mutations_for_value(value).each do |mutated_value|
        # Create a copy of the original payload
        new_payload = @original_payload.dup
        # Mutate only this specific field
        new_payload[key] = mutated_value
        mutated_payloads << new_payload
      end
    end

    mutated_payloads
  end

  private

  def mutations_for_value(value)
    case value
    when Integer
      integer_mutations(value)
    when String
      string_mutations(value)
    when TrueClass, FalseClass
      boolean_mutations(value)
    else
      []
    end
  end

  def integer_mutations(value)
    [
      -1,
      0,
      9999999999999999999, # Integer overflow
      -9999999999999999999,
      1.5,
      "string_value",
      nil
    ]
  end

  def string_mutations(value)
    [
      "",
      "' OR 1=1 --", # SQL Injection
      "<script>alert('XSS')</script>", # XSS
      "A" * 1001, # Long string
      nil,
      123
    ]
  end

  def boolean_mutations(value)
    [
      !value,
      nil,
      "true",
      0
    ]
  end
end
