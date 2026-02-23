class ChatService
  def self.ask(question)
    embedding = GeminiService.embed(question)
    return "Embedding failed." unless embedding

    chunks = VectorSearchService.search(embedding, 5)
    context = chunks.map(&:content).join("\n\n")

    GeminiService.generate(<<~PROMPT)
      Answer using ONLY this context:

      #{context}

      Question:
      #{question}
    PROMPT
  end
end
