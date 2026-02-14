class ChatService
  def self.ask(question)
    chunks = VectorSearchService.search(question)

    context = chunks.map(&:content).join("\n\n")
    byebug
    GeminiService.ask(question, context: context)
  end
end
