class ChatsController < ApplicationController
  def index
    @document = Document.find(params[:document_id])
  end

  def ask
    document = Document.find(params[:document_id])
    question = params[:question]

    question_embedding = EmbeddingService.embed(question)
    return render json: { answer: "Embedding failed" } if question_embedding.nil?

    chunks = VectorSearchService.search(question_embedding)
    context = chunks.map(&:content).join("\n")

    answer = LlmService.answer(context, question)

    render json: { answer: answer }
  end
end
