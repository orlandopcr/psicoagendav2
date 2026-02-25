class AvailabilitiesController < ApplicationController
  before_action :require_professional!

  def index
    @availabilities = current_user.availabilities.order(:day_of_week, :start_time)
    @grouped = @availabilities.group_by(&:day_of_week)
  end

  def create
    @availability = current_user.availabilities.build(availability_params)

    if @availability.save
      redirect_to availabilities_path, notice: "Bloque horario agregado"
    else
      @availabilities = current_user.availabilities.order(:day_of_week, :start_time)
      @grouped = @availabilities.group_by(&:day_of_week)
      flash.now[:alert] = @availability.errors.full_messages.join(", ")
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    availability = current_user.availabilities.find(params[:id])
    availability.destroy
    redirect_to availabilities_path, notice: "Bloque horario eliminado"
  end

  private

  def availability_params
    params.require(:availability).permit(:day_of_week, :start_time, :end_time)
  end
end
