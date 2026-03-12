class Admin::UsersController < Admin::BaseController
  before_action :set_user, only: [:show, :edit, :update, :destroy, :toggle_active, :approve, :reject]

  def index
    @users = User.all.order(created_at: :desc)
    @users = @users.where(role: params[:role]) if params[:role].present?
    @users = @users.where("first_name ILIKE :q OR last_name ILIKE :q OR email ILIKE :q", q: "%#{params[:q]}%") if params[:q].present?
    @pagy, @users = pagy(@users)
  end

  def show
    @appointments = (@user.professional_appointments.or(@user.patient_appointments))
                    .includes(:professional, :patient, :service)
                    .order(created_at: :desc)
                    .limit(10)
  end

  def edit
  end

  def update
    if @user.update(admin_user_params)
      redirect_to admin_user_path(@user), notice: "Usuario actualizado"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @user == current_user
      redirect_to admin_user_path(@user), alert: "No puedes eliminarte a ti mismo"
    else
      @user.destroy
      redirect_to admin_users_path, notice: "Usuario #{@user.full_name} eliminado"
    end
  end

  def toggle_active
    @user.update!(active: !@user.active?)
    redirect_back fallback_location: admin_users_path, notice: "Estado de usuario actualizado"
  end

  def approve
    @user.approve!
    AdminMailer.professional_approved(@user).deliver_later
    redirect_to admin_user_path(@user), notice: "Usuario #{@user.full_name} aprobado. Se le notificó por email."
  end

  def reject
    @user.reject!
    AdminMailer.professional_rejected(@user).deliver_later
    redirect_to admin_user_path(@user), notice: "Usuario #{@user.full_name} rechazado. Se le notificó por email."
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def admin_user_params
    params.require(:user).permit(:first_name, :last_name, :email, :phone, :role, :organization_id, :active)
  end
end
