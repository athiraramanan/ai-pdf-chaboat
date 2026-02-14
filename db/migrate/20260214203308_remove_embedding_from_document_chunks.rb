class RemoveEmbeddingFromDocumentChunks < ActiveRecord::Migration[7.2]
  def change
    remove_column :document_chunks, :embedding
  end
end
