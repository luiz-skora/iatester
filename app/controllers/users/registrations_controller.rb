# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController


  def create
    super do |resource|
      if resource.persisted? && !resource.active_for_authentication?
        render turbo_stream: turbo_stream.replace("registration_form", partial: "devise/registrations/confirmation_sent")
        return # Evita o redirecionamento padrão
      end
    end
  end

  protected

  # Sobrescreve os parâmetros permitidos no cadastro (Sign Up)
  def sign_up_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end

  # Sobrescreve os parâmetros permitidos na edição de perfil (Account Update)
  # Nota: O Devise exige 'current_password' por segurança para alterar e-mail ou senha
  def account_update_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :current_password)
  end

end
