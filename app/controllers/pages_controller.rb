class PagesController < ApplicationController
  skip_before_action :authenticate_user!
  layout "landing", only: [:home]
  layout "devise", only: [:pending_approval]

  def home
    @professionals = User.where(role: [:professional, :org_admin]).active.includes(:organization, :services).limit(6)
  end

  def pending_approval
  end
end
