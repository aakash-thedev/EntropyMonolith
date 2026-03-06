class RemoveUniqueIndexFromTestSessions < ActiveRecord::Migration[7.0]
  def change
    remove_index :test_sessions, [:url, :http_method]
  end
end
