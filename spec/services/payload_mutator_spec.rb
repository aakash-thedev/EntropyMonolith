require 'rails_helper'

RSpec.describe PayloadMutator do
  describe '#generate_attacks' do
    let(:original_payload) { { name: "John", age: 30 } }
    subject { described_class.new(original_payload).generate_attacks }

    it 'returns an array of payloads' do
      expect(subject).to be_an(Array)
    end

    it 'generates mutations for integer fields' do
      # Check for a payload where age is -1 (Integer mutation) and name is unchanged
      expect(subject).to include({ name: "John", age: -1 })
    end

    it 'generates mutations for string fields' do
      # Check for a payload where name is SQL injection and age is unchanged
      expect(subject).to include({ name: "' OR 1=1 --", age: 30 })
    end

    it 'follows the one-at-a-time rule' do
      # We should NOT see a payload where BOTH are mutated
      # e.g. { name: "' OR 1=1 --", age: -1 } should NOT exist
      double_mutation = { name: "' OR 1=1 --", age: -1 }
      expect(subject).not_to include(double_mutation)
    end

    it 'includes integer overflow mutations' do
      expect(subject).to include({ name: "John", age: 9999999999999999999 })
    end

    it 'includes long string mutations' do
      long_string = "A" * 1001
      expect(subject).to include({ name: long_string, age: 30 })
    end
  end
end
