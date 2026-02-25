# class VectorSearchService
#   def self.search(question_embedding, limit = 3)
#     return [] if question_embedding.nil?

#     vector = "[#{question_embedding.join(",")}]"

#     DocumentChunk
#       .order(Arel.sql("embedding <-> '#{vector}'"))
#       .limit(limit)
#   end
# end
class VectorSearchService
  def self.search(embedding, document_id:, limit: 5)
    vector = "[#{embedding.join(",")}]"

    DocumentChunk
      .where(document_id: document_id)
      .order(Arel.sql("embedding <-> '#{vector}'"))
      .limit(limit)
  end
end