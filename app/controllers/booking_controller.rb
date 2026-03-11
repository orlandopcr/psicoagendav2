class BookingController < ApplicationController
  skip_before_action :authenticate_user!

  def professionals
    @professionals = User.where(role: [:professional, :org_admin]).active.includes(:organization, :services)
    @professionals = @professionals.where("first_name ILIKE :q OR last_name ILIKE :q", q: "%#{params[:q]}%") if params[:q].present?
    @professionals = @professionals.where(specialty: params[:specialty]) if params[:specialty].present?
    @professionals = @professionals.order(:first_name)
  end

  def show_professional
    @professional = User.find(params[:id])
    @services = @professional.services.active.order(:name)

    if params[:service_id].present?
      @selected_service = @services.find_by(id: params[:service_id])
    end
    @selected_service ||= @services.first

    @date = params[:date].present? ? Date.parse(params[:date]) : Date.current
    @date = Date.current if @date < Date.current

    @week_dates = (@date.beginning_of_week..@date.end_of_week).to_a

    if @selected_service
      @slots = SlotGeneratorService.new(
        professional: @professional,
        date: @date,
        service: @selected_service
      ).call
    else
      @slots = []
    end
  end
end
