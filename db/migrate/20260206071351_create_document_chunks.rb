class CreateDocumentChunks < ActiveRecord::Migration[7.0]
  def change
    create_table :document_chunks do |t|
      t.references :document, null: false, foreign_key: true
      t.text :content, null: false

      # pgvector column
      t.column :embedding, :vector, limit: 1536

      t.timestamps
    end
  end
end
