class Users::OmniauthCallbacksController < Devise::OmniauthCallbacksController
  def google_oauth2
    role = cookies[:pending_google_role].presence || "patient"
    role = "patient" unless %w[patient professional].include?(role)
    cookies.delete(:pending_google_role, path: "/")
    @user, newly_created = User.from_omniauth(request.env["omniauth.auth"], role: role)

    if @user.persisted?
      if newly_created && @user.professional?
        AdminMailer.new_professional_signup(@user).deliver_later
      end

      if @user.active_for_authentication?
        flash[:notice] = I18n.t("devise.omniauth_callbacks.success", kind: "Google")
        sign_in_and_redirect @user, event: :authentication
      else
        redirect_to pending_approval_path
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
