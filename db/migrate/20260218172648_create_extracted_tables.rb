class CreateExtractedTables < ActiveRecord::Migration[7.2]
  def change
    create_table :extracted_tables do |t|
      t.references :document, null: false, foreign_key: true
      t.string :name
      t.timestamps
    end
  end
end