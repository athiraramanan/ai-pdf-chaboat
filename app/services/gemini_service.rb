require "faraday"
require "json"

class GeminiService
  BASE_URL = "https://generativelanguage.googleapis.com/v1beta"

  def self.generate(prompt)
    response = HTTParty.post(
      "#{BASE_URL}/models/gemini-2.5-flash:generateContent?key=#{ENV['GEMINI_API_KEY']}",
      headers: { "Content-Type" => "application/json" },
      body: {
        contents: [{ parts: [{ text: prompt }] }]
      }.to_json
    )
    binding.pry
    return nil unless response.success?
    response.dig("candidates", 0, "content", "parts", 0, "text")
  end

  def self.embed(text)
    binding.pry
    response = HTTParty.post(
      "#{BASE_URL}/models/gemini-embedding-001:embedContent?key=#{ENV['GEMINI_API_KEY']}",
      headers: { "Content-Type" => "application/json" },
      body: {
        content: { parts: [{ text: text }] }
      }.to_json
    )
    return nil unless response.success?
    binding.pry
    response.dig("embedding", "values")
  end
end
