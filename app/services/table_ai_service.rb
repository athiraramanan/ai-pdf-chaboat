# class TableAiService
#   def self.analyze(row)
#     prompt = <<~PROMPT
#       Analyze this pricing row:

#       #{row.raw_data.to_json}

#       Return JSON:
#       {
#         "derived_margin": "...",
#         "anomaly": true/false,
#         "explanation": "...",
#         "confidence": 0-100
#       }
#     PROMPT

#     response = GeminiService.generate(prompt)
#     return unless response

#     json = JSON.parse(response) rescue nil
#     return unless json

#     row.update!(
#       ai_analysis: json,
#       anomaly: json["anomaly"],
#       confidence: json["confidence"]
#     )
#   end
# end

class TableAiService
  def self.analyze(row)
    prompt = <<~PROMPT
      Analyze this pricing row:

      #{row.raw_data.to_json}

      Return JSON:
      {
        "derived_margin": "...",
        "anomaly": true/false,
        "confidence": 0-100
      }
    PROMPT

    response = GeminiService.generate(prompt)
    JSON.parse(response) rescue nil
  end
end
