class Users::OmniauthCallbacksController < Devise::OmniauthCallbacksController
  def google_oauth2
    @user = User.from_omniauth(request.env["omniauth.auth"])

    if @user.persisted?
      if @user.active_for_authentication?
        flash[:notice] = I18n.t("devise.omniauth_callbacks.success", kind: "Google")
        sign_in_and_redirect @user, event: :authentication
      else
        flash[:alert] = "Tu cuenta aún no ha sido aprobada por un administrador. Te notificaremos cuando esté lista."
        redirect_to new_user_session_path
      end
    else
      session["devise.google_data"] = request.env["omniauth.auth"].except(:extra)
      flash[:alert] = "No se pudo crear tu cuenta. #{@user.errors.full_messages.join(', ')}"
      redirect_to new_user_registration_path
    end
  end

  def failure
    flash[:alert] = "Error al autenticar con Google. Intenta de nuevo."
    redirect_to new_user_session_path
  end
end
