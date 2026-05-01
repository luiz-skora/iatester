require 'openai'

class DeepSeek < OpenAI::Client
  def initialize
    super(
      access_token: Rails.application.credentials.dig(:deepseek, :api_key),
      uri_base: "https://api.deepseek.com/v1/"
    )
  end
end


