class Admin::OrganizationsController < Admin::BaseController
  def index
    @pagy, @organizations = pagy(Organization.order(:name))
  end

  def show
    @organization = Organization.find(params[:id])
    @professionals = @organization.professionals
  end

  def new
    @organization = Organization.new(active: true, country: "Chile", primary_color: "#6366f1", secondary_color: "#8b5cf6")
  end

  def create
    @organization = Organization.new(organization_params)
    if @organization.save
      redirect_to admin_organization_path(@organization), notice: "Organización creada"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @organization = Organization.find(params[:id])
  end

  def update
    @organization = Organization.find(params[:id])
    if @organization.update(organization_params)
      redirect_to admin_organization_path(@organization), notice: "Organización actualizada"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def organization_params
    params.require(:organization).permit(:name, :description, :email, :phone, :website, :address, :city, :country, :primary_color, :secondary_color, :active)
  end
end
