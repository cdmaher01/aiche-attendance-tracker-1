require "rails_helper"

# Unit tests for the Event "date added" ordering used by the Events page (US-2 AC-2.2).
RSpec.describe Event, type: :model do
     def create_event(name, **attributes)
          Event.create!(event_name: name, event_time: 1.week.from_now, event_type: "General Meeting",
   **attributes)
     end

     # T-EVT-1 (sunny): newest_first lists the most recently added event first.
     it "orders events newest added first" do
          older = create_event("Older", created_at: 2.days.ago)
          newer = create_event("Newer", created_at: 1.hour.ago)

          expect(Event.newest_first).to eq([ newer, older ])
     end

     # T-EVT-2 (rainy): Events added at the exact same time still have a fixed order (last saved first).
     it "keeps a fixed order for events added at the same time" do
          same_time = 1.hour.ago
          first_saved = create_event("First saved", created_at: same_time)
          second_saved = create_event("Second saved", created_at: same_time)

          expect(Event.newest_first).to eq([ second_saved, first_saved ])
     end
end
