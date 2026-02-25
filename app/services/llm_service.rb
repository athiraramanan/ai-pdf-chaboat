# class LlmService
#   def self.answer(context, question)
#     url = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=#{ENV['GEMINI_API_KEY']}"

#     prompt = <<~PROMPT
#       Answer the question using ONLY the provided context.
#       If not found, say:
#       "The document does not contain this information."

#       Context:
#       #{context}

#       Question:
#       #{question}
#     PROMPT

#     response = HTTParty.post(
#       url,
#       headers: { "Content-Type" => "application/json" },
#       body: {
#         contents: [
#           {
#             parts: [
#               { text: prompt }
#             ]
#           }
#         ]
#       }.to_json
#     )

#     unless response.success?
#       Rails.logger.error("Gemini Error: #{response.body}")
#       return "Gemini API error."
#     end

#     response["candidates"][0]["content"]["parts"][0]["text"]
#   end
# end
