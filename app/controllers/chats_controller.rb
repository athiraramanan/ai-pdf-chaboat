class ChatsController < ApplicationController
  def index
    @documents = Document.order(created_at: :desc)
    @document_id = params[:document_id] || @documents.first&.id
  end

  def ask
    document = Document.find_by(id: params[:document_id])
    return render json: { answer: "Invalid document." } unless document

    question = params[:question]

    # 🔹 Detect pricing simulation question
    if question.match(/margin.*\d+%/i)
      return handle_margin_simulation(document, question)
    end

    # 🔹 Normal RAG flow
    embedding = GeminiService.embed(question)
    return render json: { answer: "Embedding failed." } unless embedding

    vector = "[#{embedding.join(",")}]"

    chunks = DocumentChunk
               .where(document_id: document.id)
               .order(Arel.sql("embedding <-> '#{vector}'"))
               .limit(10)

    context = chunks.map(&:content).join("\n")

    answer = GeminiService.generate(<<~PROMPT)
      Use ONLY the context below to answer:

      #{context}

      Question:
      #{question}
    PROMPT

    render json: { answer: answer }
  end

  private

  #
  def handle_margin_simulation(document, question)
    model = question.match(/HVAC-[A-Z0-9]+/i)&.to_s
    return render json: { answer: "Please specify model name." } unless model
    row = ExtractedRow
            .joins(:extracted_table)
            .where("raw_data::text ILIKE ?", "%#{model}%")
            .first

    return render json: { answer: "Model not found." } unless row
    values = row.raw_data["row"].strip.split(/\s+/)
    base_cost = values[1]
    region_adj = values[2]
    volume_disc = values[3]
    new_margin = question.match(/(\d+)%/)[1].to_f
    result = PricingEngine.calculate(
      base_cost: base_cost,
      region_adj: region_adj,
      volume_disc: volume_disc,
      margin: new_margin
    )
    p "#{result} resultresultresult"
    render json: {
      answer: "With #{new_margin}% margin, final price would be #{result[:final_price]}"
    }
  end
end
# (Base + RegionAdj) × (1 + Margin%)
