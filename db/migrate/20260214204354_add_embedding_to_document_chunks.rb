class AddEmbeddingToDocumentChunks < ActiveRecord::Migration[7.2]
  def change
    add_column :document_chunks, :embedding, :vector, limit: 1536
  end
end
