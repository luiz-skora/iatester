namespace :ai do
  desc "Sincroniza modelos das APIs e popula a tabela AiModel (Filtro Texto Puro)"
  task sync_configs: :environment do
    puts "--- Iniciando Sincronização de Configurações (Abril 2026) ---"

    # --- 1. OPENAI ---
    begin
      client_oa = OpenAI::Client.new
      res_oa = client_oa.models.list
      # Filtro para remover modelos multimodais e experimentais de áudio/imagem
      exclude_oa = ["audio", "image", "realtime", "search", "transcribe", "tts", "codex", "instruct"]
      oa_list = res_oa["data"].select do |m|
        m["id"].start_with?("gpt") && exclude_oa.none? { |word| m["id"].include?(word) }
      end.map { |m| m["id"] }.sort

      update_ai_model("openai", "gpt-4o-mini", oa_list)
      puts "✓ OpenAI sincronizada (#{oa_list.count} modelos)."
    rescue => e; puts "Erro OpenAI: #{e.message}"; end

    # --- 2. DEEPSEEK ---
    begin
      client_ds = DeepSeek.new
      res_ds = client_ds.models.list
      ds_list = res_ds["data"].map { |m| m["id"] }
      default_ds = ds_list.include?("deepseek-chat") ? "deepseek-chat" : "deepseek-v4-flash"
      update_ai_model("deepseek", default_ds, ds_list)
      puts "✓ DeepSeek sincronizada (#{ds_list.count} modelos)."
    rescue => e; puts "Erro DeepSeek: #{e.message}"; end

    # --- 3. GEMINI ---
    begin
      require 'net/http'
      key = Rails.application.credentials.dig(:gemini, :api_key)
      url = "https://generativelanguage.googleapis.com/v1beta/models?key=#{key}"
      response = Net::HTTP.get(URI(url))
      res_ge = JSON.parse(response)

      # Filtro para remover robótica, áudio (lyria), tts, imagem e pesquisa profunda (cara)
      exclude_ge = ["image", "tts", "robotics", "computer-use", "clip", "lyria", "research", "banana"]
      ge_list = res_ge["models"].select do |m|
        m["supportedGenerationMethods"].include?("generateContent") &&
        exclude_ge.none? { |word| m["name"].include?(word) }
      end.map { |m| m["name"].gsub('models/', '') }.sort

      update_ai_model("gemini", "gemini-flash-latest", ge_list)
      puts "✓ Gemini sincronizada (#{ge_list.count} modelos)."
    rescue => e; puts "Erro Gemini: #{e.message}"; end

    puts "--- Sincronização Concluída ---"
  end

  def update_ai_model(provider, default, list)
    # Atualiza ou cria a linha única para cada provedor
    AiModel.find_or_initialize_by(ai_provider: provider).tap do |am|
      am.model_default = default
      am.models_active = list
      am.active = true
      am.save!
    end
  end
end
