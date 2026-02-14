# class LlmService
#   def self.answer(context, question)
#     prompt = <<~PROMPT
#       You are a helpful AI assistant.
#       Answer ONLY from the provided context.
#       If not found, say:
#       "The document does not contain this information."

#       Context:
#       #{context}

#       Question:
#       #{question}
#     PROMPT

#     response = HTTParty.post(
#       "https://api.openai.com/v1/chat/completions",
#       headers: {
#         "Authorization" => "Bearer #{ENV['OPENAI_API_KEY']}",
#         "Content-Type" => "application/json"
#       },
#       body: {
#         model: "gpt-4o-mini",
#         messages: [
#           { role: "user", content: prompt }
#         ],
#         temperature: 0.2
#       }.to_json
#     )

#     if response.success?
#       response["choices"][0]["message"]["content"]
#     else
#       Rails.logger.error("OpenAI LLM Error: #{response.body}")
#       "Error generating answer."
#     end
#   end
# end
class LlmService
  def self.answer(context, question)
    prompt = <<~PROMPT
      Answer the question using ONLY the provided context.
      If not found, say:
      "The document does not contain this information."

      Context:
      #{context}

      Question:
      #{question}
    PROMPT

    response = HTTParty.post(
      "http://localhost:11434/api/generate",
      headers: { "Content-Type" => "application/json" },
      body: {
        model: "phi3",
        prompt: prompt,
        stream: false
      }.to_json
    )

    if response.success?
      response["response"]
    else
      "Local LLM error."
    end
  end
end
