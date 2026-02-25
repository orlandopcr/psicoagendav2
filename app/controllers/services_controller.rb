class ServicesController < ApplicationController
  before_action :require_professional!
  before_action :set_service, only: [:edit, :update, :destroy]

  def index
    @services = current_user.services.order(:name)
  end

  def new
    @service = current_user.services.build(active: true, duration_minutes: 60, color: "#6366f1", currency: "CLP")
  end

  def create
    ensure_user_has_organization
    @service = current_user.services.build(service_params)
    @service.organization = current_user.organization

    if @service.save
      redirect_to services_path, notice: "Servicio creado exitosamente"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @service.update(service_params)
      redirect_to services_path, notice: "Servicio actualizado"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @service.destroy
    redirect_to services_path, notice: "Servicio eliminado"
  end

  private

  def set_service
    @service = current_user.services.find(params[:id])
  end

  def service_params
    params.require(:service).permit(:name, :description, :duration_minutes, :price, :currency, :color, :active, :online, :meeting_url)
  end

  def ensure_user_has_organization
    return if current_user.organization.present?

    org = Organization.first || Organization.create!(
      name: "#{current_user.full_name} - Consulta",
      email: current_user.email,
      city: "Santiago",
      country: "Chile"
    )
    current_user.update!(organization: org)
    current_user.reload
  end
end
