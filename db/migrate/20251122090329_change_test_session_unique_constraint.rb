class ChangeTestSessionUniqueConstraint < ActiveRecord::Migration[7.0]
  def change
    remove_index :test_sessions, :title
    add_index :test_sessions, [:url, :http_method], unique: true
  end
end
