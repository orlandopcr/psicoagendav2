module ApplicationHelper
  include Pagy::Frontend

  def active_nav?(path)
    if request.path.start_with?(path)
      "bg-indigo-50 text-indigo-700"
    else
      "text-gray-600 hover:text-gray-900 hover:bg-gray-50"
    end
  end
end
