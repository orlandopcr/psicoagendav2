class ApplicationController < ActionController::Base
  include Pagy::Backend

  before_action :authenticate_user!

  private

  def after_sign_in_path_for(resource)
    if resource.admin?
      admin_dashboard_path
    elsif resource.professional? || resource.org_admin?
      professional_dashboard_path
    else
      patient_dashboard_path
    end
  end

  def require_professional!
    unless current_user.professional? || current_user.org_admin? || current_user.admin?
      redirect_to root_path, alert: "No tienes permisos para acceder a esta sección"
    end
  end

  def require_admin!
    unless current_user.admin?
      redirect_to root_path, alert: "No tienes permisos de administrador"
    end
  end
end
