class CreateTestSessions < ActiveRecord::Migration[7.0]
  def change
    create_table :test_sessions do |t|
      t.string :title
      t.string :http_method
      t.string :url
      t.jsonb :headers
      t.jsonb :params
      t.jsonb :authorization
      t.text :body

      t.timestamps
    end
    add_index :test_sessions, :title, unique: true
  end
end
