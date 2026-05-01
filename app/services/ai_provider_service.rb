require "openai"
require "net/http"
require "uri"
require "json"

class AiProviderService
  def initialize(ai_test)
    @ai_test = ai_test
  end

  def call(&block)
    @ai_test.processing!
    @ai_test.update!(estimated_tokens: estimate_tokens)

    case @ai_test.provider
    when "openai"   then request_openai(&block)
    when "deepseek" then request_deepseek(&block)
    when "gemini"   then request_gemini(&block)
    else raise ArgumentError, "Provedor desconhecido: #{@ai_test.provider}"
    end
  rescue StandardError => e
    Rails.logger.error("[AiProviderService] Falha na requisição: #{e.message}")
    @ai_test.update!(response_text: "Erro: #{e.message}", status: :failed)
  end

  def estimate_tokens
    encoding = Tiktoken.get_encoding("cl100k_base")
    full_text = "#{@ai_test.system_instructions} #{@ai_test.prompt}"
    encoding.encode(full_text).length
  end

  private

  def request_openai(&block)
    client = OpenAI::Client.new
    client.chat(parameters: openai_deepseek_params("gpt-4o-mini", &block))
  end

  def request_deepseek(&block)
    client = DeepSeek.new
    client.chat(parameters: openai_deepseek_params("deepseek-chat", &block))
  end

  def openai_deepseek_params(default_model, &block)
    params = {
      model: @ai_test.ai_model.presence || default_model,
      messages: messages_payload,
      temperature: @ai_test.temperature || 0.7,
      max_tokens: @ai_test.max_tokens || 500,
      stream: block
    }
    params[:top_p] = @ai_test.top_p if @ai_test.top_p.present?
    params[:response_format] = { type: "json_object" } if @ai_test.json?
    params
  end

  def messages_payload
    payload =[]
    payload << { role: "system", content: @ai_test.system_instructions } if @ai_test.system_instructions.present?
    payload << { role: "user", content: @ai_test.prompt }
    payload
  end

  # --- Implementação Nativa para Gemini (Net::HTTP) ---
  def request_gemini(&block)
    model = @ai_test.ai_model.presence || "gemini-1.5-flash"
    api_key = Rails.application.credentials.dig(:gemini, :api_key)

    # Define o endpoint correto para streaming (SSE) ou sync
    endpoint = block_given? ? "streamGenerateContent?alt=sse&" : "generateContent?"
    uri = URI("https://generativelanguage.googleapis.com/v1beta/models/#{model}:#{endpoint}key=#{api_key}")

    Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
      request = Net::HTTP::Post.new(uri)
      request["Content-Type"] = "application/json"
      request.body = gemini_payload.to_json

      http.request(request) do |response|
        # Verifica se a API retornou erro (ex: 400 Bad Request, 403 Forbidden)
        unless response.is_a?(Net::HTTPSuccess)
          error_msg = JSON.parse(response.body).dig("error", "message") rescue response.body
          raise "Erro na API Gemini (#{response.code}): #{error_msg}"
        end

        if block_given?
          parse_sse_stream(response, &block)
        else
          JSON.parse(response.body)
        end
      end
    end
  end


  # Faz o parse do Server-Sent Events (SSE) nativamente
  def parse_sse_stream(response, &block)
    buffer = ""
    response.read_body do |chunk|
      buffer += chunk

      # O Gemini separa os eventos SSE com \r\n\r\n
      while (index = buffer.index("\r\n\r\n"))
        event = buffer.slice!(0..index + 3)

        # Ignora linhas vazias ou comentários SSE
        next unless event.start_with?("data: ")

        data_str = event.sub("data: ", "").strip
        next if data_str.empty? || data_str == "[DONE]"

        begin
          parsed_chunk = JSON.parse(data_str)
          yield parsed_chunk
        rescue JSON::ParserError => e
          Rails.logger.error("[AiProviderService] Erro no parse do chunk Gemini: #{e.message} | Chunk: #{data_str}")
        end
      end
    end
  end

  def gemini_payload
    prompt_final = "System: #{@ai_test.system_instructions}\n\nUser: #{@ai_test.prompt}"

    payload = {
      contents:[{ role: "user", parts: [{ text: prompt_final }] }],
      generationConfig: {
        temperature: @ai_test.temperature || 0.7,
        maxOutputTokens: @ai_test.max_tokens || 500,
        topP: @ai_test.top_p || 1.0
      }
    }

    payload[:generationConfig][:response_mime_type] = "application/json" if @ai_test.json?
    payload
  end

  # NOTA ARQUITETURAL: Este método é código morto.
  # O AiTestJob não o chama, logo a telemetria não é salva no banco.
  def handle_response(res)
    raise res.dig("error", "message") if res.is_a?(Hash) && res["error"]

    content = extract_content(res)
    raise "Resposta vazia ou formato desconhecido." if content.blank?

    usage = extract_usage(res)
    @ai_test.update!(
      response_text: content,
      raw_response: res,
      status: :completed,
      prompt_tokens: usage[:prompt],
      completion_tokens: usage[:completion],
      total_tokens: usage[:total],
      reasoning_tokens: usage[:reasoning]
    )
  end

  def extract_content(res)
    if @ai_test.provider == "gemini"
      res.dig("candidates", 0, "content", "parts", 0, "text")
    else
      res.dig("choices", 0, "message", "content")
    end
  end

  def extract_usage(res)
    if @ai_test.provider == "gemini"
      {
        prompt: res.dig("usageMetadata", "promptTokenCount"),
        completion: res.dig("usageMetadata", "candidatesTokenCount"),
        total: res.dig("usageMetadata", "totalTokenCount"),
        reasoning: res.dig("usageMetadata", "thoughtsTokenCount")
      }
    else
      u = res["usage"] || {}
      {
        prompt: u["prompt_tokens"],
        completion: u["completion_tokens"],
        total: u["total_tokens"],
        reasoning: u.dig("completion_tokens_details", "reasoning_tokens")
      }
    end
  end
end
