class PagesController < ApplicationController
  skip_before_action :authenticate_user!
  layout :page_layout

  def home
    @professionals = User.where(role: [:professional, :org_admin]).active.includes(:organization, :services).limit(6)
  end

  def pending_approval
  end

  private

  def page_layout
    case action_name
    when "home" then "landing"
    when "pending_approval" then "devise"
    end
  end
end
