class CreateTestRuns < ActiveRecord::Migration[7.0]
  def change
    create_table :test_runs do |t|
      t.references :test_session, null: false, foreign_key: true
      t.string :status_summary
      t.string :chaos_level
      t.integer :total_attacks
      t.integer :failures_count

      t.timestamps
    end
  end
end
