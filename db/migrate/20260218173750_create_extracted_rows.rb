class CreateExtractedRows < ActiveRecord::Migration[7.2]
  def change
    create_table :extracted_rows do |t|
      t.references :extracted_table, null: false, foreign_key: true
      t.jsonb :raw_data
      t.jsonb :ai_analysis
      t.float :confidence
      t.boolean :anomaly, default: false
      t.timestamps
    end
  end
end
