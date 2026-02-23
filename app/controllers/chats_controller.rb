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

    # Margin Difference
    if question.scan(/(\d+)%/).flatten.size >= 2
      result = SimulationService.margin_difference(document, question)

      return render json: {
          answer: format_simulation_response(result)
        }
    end

    # Single Margin
    if question.match(/margin.*\d+%/i)
      return render json: SimulationService.single_margin(document, question)
    end

    if question.match(/break.?even|reach.*\d+/i)
      return render json: SimulationService.break_even(document, question)
    end

    # Revenue
    if question.match(/revenue|sales impact/i)
      return render json: RevenueService.project(document, question)
    end

    # Risk
    if question.match(/risk/i)
      return render json: RiskService.analyze(document, question)
    end

    # -----------------------
    # Default RAG Flow
    # -----------------------
    embedding = GeminiService.embed(question)
    return render json: { answer: "Embedding failed." } unless embedding

    chunks = VectorSearchService.search(embedding, 10)
    context = chunks.map(&:content).join("\n")

    answer = GeminiService.generate(<<~PROMPT)
      Use ONLY the context below to answer.

      #{context}

      Question:
      #{question}
    PROMPT

    render json: { answer: answer }
  end

  private

  def format_simulation_response(result)
    return result[:answer] if result[:answer]

    <<~TEXT
    Model: #{result[:model]}

    Margin #{result[:margin_1]}% → #{result[:price_1]}
    Margin #{result[:margin_2]}% → #{result[:price_2]}

    Difference: #{result[:difference]}
    Percentage Impact: #{result[:percentage_impact]}%
    TEXT
  end

end
