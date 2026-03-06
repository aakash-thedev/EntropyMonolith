class CreateAttackLogs < ActiveRecord::Migration[7.0]
  def change
    create_table :attack_logs do |t|
      t.references :test_run, null: false, foreign_key: true
      t.jsonb :payload_used
      t.integer :status_code
      t.integer :duration_ms
      t.string :error_type

      t.timestamps
    end
  end
end
