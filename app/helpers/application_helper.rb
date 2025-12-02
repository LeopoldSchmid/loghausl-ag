module ApplicationHelper
  def flash_class(type)
    case type.to_sym
    when :notice, :info
      "flash-notice"
    when :success
      "flash-success"
    when :error, :alert
      "flash-error"
    when :warning
      "flash-warning"
    else
      "flash-info"
    end
  end
end
