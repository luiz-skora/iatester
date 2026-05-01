class ApplicationController < ActionController::Base

  layout :set_layout

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name])
  end

  private

  def set_layout
    if user_signed_in?
      "signed" # O layout padrão para quem está logado
    else
      "unsigned"    # O layout para quem é visitante
    end
  end
end
