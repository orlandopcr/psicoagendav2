class PagesController < ApplicationController
  skip_before_action :authenticate_user!
  layout "landing", only: [:home]

  def home
    @professionals = User.where(role: [:professional, :org_admin]).active.includes(:organization, :services).limit(6)
  end
end
