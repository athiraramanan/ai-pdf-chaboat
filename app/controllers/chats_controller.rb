# class ChatsController < ApplicationController
#   def index
#     @document = Document.find(params[:document_id])
#   end

#   def ask
#     document = Document.find(params[:document_id])
#     question = params[:question]

#     question_embedding = EmbeddingService.embed(question)
#     return render json: { answer: "Embedding failed" } if question_embedding.nil?

#     chunks = VectorSearchService.search(question_embedding)
#     context = chunks.map(&:content).join("\n")

#     answer = LlmService.answer(context, question)

#     render json: { answer: answer }
#   end
# end
class ChatsController < ApplicationController
  def index
    @documents = Document.order(created_at: :desc)
    @document_id = params[:document_id] || @documents.first&.id
  end

  def ask
    document = Document.find_by(id: params[:document_id])
    return render json: { answer: "Invalid document." } unless document

    question = params[:question]

    question_embedding = EmbeddingService.embed(question)
    return render json: { answer: "Embedding failed." } unless question_embedding

    question_vector = "[#{question_embedding.join(",")}]"

    chunks = DocumentChunk
               .where(document_id: document.id)
               .order(Arel.sql("embedding <-> '#{question_vector}'"))
               .limit(4)

    context = chunks.map(&:content).join("\n")

    answer = LlmService.answer(context, question)

    render json: { answer: answer }
  end
end
