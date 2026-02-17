class ChatsController < ApplicationController
  def index
    @documents = Document.order(created_at: :desc)
    @document_id = params[:document_id] || @documents.first&.id
  end

  def ask
  document = Document.find_by(id: params[:document_id])
  return render json: { answer: "Invalid document." } unless document

  question = params[:question]

  table_match = question.match(/table\s+\d+/i)

  if table_match
    label = table_match[0]

    chunks = DocumentChunk
               .where(document_id: document.id)
               .where("content ~* ?", "\\m#{label}\\M")
  else
    embedding = EmbeddingService.embed(question)
    return render json: { answer: "Embedding failed." } unless embedding

    vector = "[#{embedding.join(",")}]"

    chunks = DocumentChunk
               .where(document_id: document.id)
               .order(Arel.sql("embedding <-> '#{vector}'"))
               .limit(12)
  end

  return render json: { answer: "No relevant content found." } if chunks.empty?

  context = chunks.map(&:content).join("\n\n")

  answer = LlmService.answer(context, question)

  render json: { answer: answer }
end

end
