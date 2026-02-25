class NotificationsController < ApplicationController
  def index
    @pagy, @notifications = pagy(current_user.notifications.order(created_at: :desc), items: 20)
  end

  def mark_as_read
    notification = current_user.notifications.find(params[:id])
    notification.mark_as_read!
    redirect_back fallback_location: notifications_path
  end

  def mark_all_as_read
    current_user.notifications.unread.update_all(read: true, read_at: Time.current)
    redirect_to notifications_path, notice: "Todas las notificaciones marcadas como leídas"
  end
end
