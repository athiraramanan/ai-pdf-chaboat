# class EmbeddingService
#   def self.embed(text)
#     response = HTTParty.post(
#       "https://api.openai.com/v1/embeddings",
#       headers: {
#         "Authorization" => "Bearer #{ENV['OPENAI_API_KEY']}",
#         "Content-Type" => "application/json"
#       },
#       body: {
#         model: "text-embedding-3-small",
#         input: text
#       }.to_json
#     )

#     if response.success?
#       response["data"][0]["embedding"]
#     else
#       Rails.logger.error("OpenAI Embedding Error: #{response.body}")
#       nil
#     end
#   end
# end
class EmbeddingService
  def self.embed(text)
    response = HTTParty.post(
      "http://localhost:11434/api/embeddings",
      headers: { "Content-Type" => "application/json" },
      body: {
        model: "nomic-embed-text",
        prompt: text
      }.to_json
    )

    if response.success?
      response["embedding"]
    else
      Rails.logger.error("Embedding error: #{response.body}")
      nil
    end
  end
end
