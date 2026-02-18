require "faraday"
require "json"

# class GeminiService
#   GEMINI_URL =
#     "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"

#   def self.ask(question, context: "")
#     payload = {
#       contents: [
#         {
#           role: "user",
#           parts: [
#             { text: system_prompt(context) },
#             { text: question }
#           ]
#         }
#       ]
#     }

#     response = Faraday.post(
#       "#{GEMINI_URL}?key=#{ENV['GEMINI_API_KEY']}",
#       payload.to_json,
#       { "Content-Type" => "application/json" }
#     )
#     byebug
#     body = JSON.parse(response.body)
#     byebug
#     body
#       .dig("candidates", 0, "content", "parts", 0, "text") ||
#       "⚠️ Gemini returned no answer"
#   rescue => e
#     Rails.logger.error("Gemini error: #{e.message}")
#     "⚠️ Gemini error"
#   end

#   def self.system_prompt(context)
#     <<~TEXT
#       You are an AI assistant answering questions strictly using the provided document context.
#       If the answer is not present in the context, say:
#       "I could not find that information in the document."

#       DOCUMENT CONTEXT:
#       #{context}
#     TEXT
#   end
# end
class GeminiService
  BASE_URL = "https://generativelanguage.googleapis.com/v1beta"

  def self.generate(prompt)
    response = HTTParty.post(
      "#{BASE_URL}/models/gemini-2.5-flash:generateContent?key=#{ENV['GEMINI_API_KEY']}",
      headers: { "Content-Type" => "application/json" },
      body: {
        contents: [
          {
            parts: [{ text: prompt }]
          }
        ]
      }.to_json
    )

    return nil unless response.success?

    response.dig("candidates", 0, "content", "parts", 0, "text")
  end

  def self.embed(text)
    response = HTTParty.post(
      "#{BASE_URL}/models/gemini-embedding-001:embedContent?key=#{ENV['GEMINI_API_KEY']}",
      headers: { "Content-Type" => "application/json" },
      body: {
        content: {
          parts: [{ text: text }]
        }
      }.to_json
    )

    return nil unless response.success?

    response.dig("embedding", "values")
  end
end
