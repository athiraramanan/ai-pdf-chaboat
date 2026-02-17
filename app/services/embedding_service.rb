class EmbeddingService
  def self.embed(text)
    url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-embedding-001:embedContent?key=#{ENV['GEMINI_API_KEY']}"

    response = HTTParty.post(
      url,
      headers: { "Content-Type" => "application/json" },
      body: {
        content: {
          parts: [
            { text: text }
          ]
        }
      }.to_json
    )

    unless response.success?
      Rails.logger.error("Gemini Embedding Error: #{response.body}")
      return nil
    end

    response["embedding"]["values"]
  end
end
