class ChatsController < ApplicationController
  def index
    @documents = Document.order(created_at: :desc)
    @document_id = params[:document_id] || @documents.first&.id
  end

  def ask
    document = Document.find_by(id: params[:document_id])
    return render json: { answer: "Invalid document." } unless document

    question = params[:question].to_s.strip
    return render json: { answer: "Question cannot be blank." } if question.blank?

    embedding = GeminiService.embed(question)
    return render json: { answer: "Embedding failed." } unless embedding

    chunks = VectorSearchService.search(
      embedding,
      document_id: params[:document_id],
      limit: 10
    )

    context = chunks.map(&:content).join("\n")

    answer = SimulationRagService.solve(
      question: question,
      context: context
    )

    render json: { answer: answer }
  end
end
