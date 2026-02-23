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
  def self.search(embedding, limit = 5)
    vector = "[#{embedding.join(",")}]"

    DocumentChunk
      .order(Arel.sql("embedding <-> '#{vector}'"))
      .limit(limit)
  end
end
