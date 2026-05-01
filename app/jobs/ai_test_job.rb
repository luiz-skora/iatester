class AiTestJob < ApplicationJob
  queue_as :default

  def perform(ai_test)
    Rails.logger.info("[AiTestJob] Iniciando processamento | TestID: #{ai_test.id} | Provider: #{ai_test.provider} | UserID: #{ai_test.user_id}")

    full_content = ""
    stream_name = "ai_results_user_#{ai_test.user_id}"

    # PASSO 1: Injetar o container de streaming na aba correta
    ai_test.broadcast_update_to(
      stream_name,
      target: "#{ai_test.provider}-res",
      partial: "ai_tests/streaming_container",
      locals: { ai_test: ai_test }
    )

    Rails.logger.debug("[AiTestJob] Container de streaming injetado via Turbo | TestID: #{ai_test.id}")

    # PASSO 2: Iniciar o streaming
    AiProviderService.new(ai_test).call do |chunk|
      content = extract_chunk_content(chunk, ai_test.provider)
      next if content.blank?

      full_content += content

      # PASSO 3: Dar o APPEND de cada pedaço de texto
      Turbo::StreamsChannel.broadcast_append_to(
        stream_name,
        target: "streaming_text_#{ai_test.id}",
        content: content
      )
    end

    Rails.logger.info("[AiTestJob] Streaming concluído | TestID: #{ai_test.id} | ContentLength: #{full_content.length}")

    # PASSO 4: Salvar o resultado final e atualizar a telemetria
    ai_test.update!(response_text: full_content, status: :completed)

    Rails.logger.debug("[AiTestJob] Registro atualizado no banco | TestID: #{ai_test.id}")

    # Opcional: Enviar a partial final (com formatação Markdown e telemetria)
    ai_test.broadcast_update_to(
      stream_name,
      target: "#{ai_test.provider}-res",
      partial: "ai_tests/result",
      locals: { ai_test: ai_test }
    )

    Rails.logger.info("[AiTestJob] Processamento finalizado e broadcast enviado | TestID: #{ai_test.id}")
  end

  private

  def extract_chunk_content(chunk, provider)
    if provider == "gemini"
      # Estrutura do chunk no streaming do Gemini
      chunk.dig("candidates", 0, "content", "parts", 0, "text")
    else
      # Estrutura do chunk no streaming da OpenAI/DeepSeek
      chunk.dig("choices", 0, "delta", "content")
    end
  end
end
