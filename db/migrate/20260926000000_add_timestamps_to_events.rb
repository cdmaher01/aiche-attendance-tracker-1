# US-2 AC-2.2: events need a "date added" (created_at) so the newest can be listed first.
class AddTimestampsToEvents < ActiveRecord::Migration[8.0]
  def change
    # Existing events are given the current time as their "date added".
    add_timestamps :events, null: false, default: -> { "CURRENT_TIMESTAMP" }
  end
end
