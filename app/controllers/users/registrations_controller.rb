class Users::RegistrationsController < Devise::RegistrationsController
  protected

  def build_resource(hash = {})
    super
    return unless resource.role.in?(%w[professional org_admin])

    if params[:independent_professional] == "1"
      # Profesional particular: crear organización automática
      resource.after_save_organization = :particular
    elsif params[:organization_id].present?
      resource.organization_id = params[:organization_id]
    elsif params[:organization_name].present?
      org = Organization.create(
        name: params[:organization_name],
        city: params[:organization_city],
        country: "Chile",
        organization_type: :clinic,
        email: resource.email
      )
      resource.organization = org if org.persisted?
    end
  end

  def after_sign_up_path_for(resource)
    if resource.professional? || resource.org_admin?
      create_organization_if_needed(resource)
      dashboard_path
    else
      dashboard_path
    end
  end

  def after_inactive_sign_up_path_for(resource)
    if resource.professional? || resource.org_admin?
      create_organization_if_needed(resource)
    end
    new_user_session_path
  end

  private

  def create_organization_if_needed(user)
    return if user.organization.present?

    org = Organization.create_particular_for(user)
    user.update!(organization: org)
  end

  def sign_up_params
    params.require(:user).permit(:first_name, :last_name, :email, :phone, :password, :password_confirmation, :role)
  end

  def account_update_params
    params.require(:user).permit(:first_name, :last_name, :email, :phone, :password, :password_confirmation, :current_password)
  end
end
