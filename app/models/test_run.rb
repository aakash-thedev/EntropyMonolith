class TestRun < ApplicationRecord
  belongs_to :test_session
  has_many :attack_logs, dependent: :destroy
end
