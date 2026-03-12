class Users::RegistrationsController < Devise::RegistrationsController
  layout "devise"

  protected

  def after_sign_up_path_for(resource)
    create_organization_if_needed(resource) if resource.professional? || resource.org_admin?
    dashboard_path
  end

  def after_inactive_sign_up_path_for(resource)
    create_organization_if_needed(resource) if resource.professional? || resource.org_admin?
    AdminMailer.new_professional_signup(resource).deliver_later
    flash[:notice] = "Tu cuenta fue creada exitosamente. Un administrador revisará tu solicitud y te notificaremos cuando esté aprobada."
    new_user_session_path
  end

  private

  def create_organization_if_needed(user)
    return if user.organization.present?

    org = Organization.create_particular_for(user)
    user.update!(organization: org)
  end

  def sign_up_params
    params.require(:user).permit(:first_name, :last_name, :email, :phone, :password, :password_confirmation, :role, :specialty)
  end

  def account_update_params
    params.require(:user).permit(:first_name, :last_name, :email, :phone, :password, :password_confirmation, :current_password)
  end
end
