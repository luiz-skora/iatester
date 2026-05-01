class AiTestsController < ApplicationController
  before_action :authenticate_user!

  def index
    @ai_tests = current_user.ai_tests.order(created_at: :desc)
  end

  def show
    @ai_test = current_user.ai_tests.find(params[:id])
  end

  def create
    unless current_user.api_access?
      return redirect_to root_path, alert: "Você não tem permissão para disparar requisições."
    end

    @ai_test = current_user.ai_tests.build(ai_test_params)

    if @ai_test.save
      # OBRIGATÓRIO: Enfileira no banco e libera a thread do Puma imediatamente
      AiTestJob.perform_later(@ai_test)

      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to root_path, notice: "Requisição enviada com sucesso!" }
      end
    else
      redirect_to root_path, alert: "Erro ao processar parâmetros: #{@ai_test.errors.full_messages.join(', ')}"
    end
  end

  private

  def ai_test_params
    params.expect(ai_test:[:provider, :ai_model, :temperature, :max_tokens, :top_p, :system_instructions, :prompt, :response_format])
  end
end
