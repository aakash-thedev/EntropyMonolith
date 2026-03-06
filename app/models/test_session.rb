class TestSession < ApplicationRecord
  has_many :test_runs, dependent: :destroy

  before_validation :generate_title

  private

  def generate_title
    return if title.present?
    
    path_segment = URI(url).path rescue url
    last_segment = path_segment.split('/').last
    self.title = "[#{http_method}] #{path_segment} - #{last_segment} - #{Time.now.to_i}"
  end
end
