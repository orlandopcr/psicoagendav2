class Users::RegistrationsController < Devise::RegistrationsController
  before_action :configure_sign_up_params, only: [:create]

  private

  def configure_sign_up_params
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name, :last_name, :phone, :role])
  end

  def after_sign_up_path_for(resource)
    if resource.professional? || resource.org_admin?
      professional_dashboard_path
    else
      patient_dashboard_path
    end
  end
end
