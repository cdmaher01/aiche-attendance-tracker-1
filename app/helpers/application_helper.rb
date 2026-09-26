module ApplicationHelper
  # One place to change how event dates look across the app.
  def event_time_label(event)
    event.event_time.strftime("%a, %b %-d, %Y · %-I:%M %p")
  end
end
