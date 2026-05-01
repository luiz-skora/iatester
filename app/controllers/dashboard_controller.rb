class DashboardController < ApplicationController
  before_action :authenticate_user!
  layout "signed"

  def index
    # Aqui buscaremos o histórico de testes do usuário no futuro
    @ai_test = current_user.ai_tests.new
    @ai_configs = AiModel.where(active: true).index_by(&:ai_provider)
  end
end
