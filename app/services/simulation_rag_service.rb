class SimulationRagService
  class << self

    PRICING_RULES = <<~RULES
      Pricing Formula:

      Final Price = (Base Cost + Region Adjustment - Volume Discount) * (1 + Margin / 100)

      Explanation:
      - Base Cost = product manufacturing cost
      - Region Adjustment = logistics or region-based cost
      - Volume Discount = bulk discount
      - Margin = percentage markup

      Always show:
      Model
      Margin values
      Final prices
      Difference
      Percentage impact
    RULES

    def solve(question:, context:)
      prompt = <<~PROMPT
        You are a pricing simulation engine.

        #{PRICING_RULES}

        Table Data:
        #{context}

        User Question:
        #{question}

        Perform the calculation using the formula.
        If the question compares margins, calculate both and show the difference.

        Return a clear answer.
      PROMPT

      GeminiService.generate(prompt)
    end

  end
end