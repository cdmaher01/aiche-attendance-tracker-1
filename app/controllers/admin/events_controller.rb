module Admin
     class EventsController < BaseController
          before_action :set_event, only: [ :edit, :update, :destroy ]
          before_action :load_form_options, only: [ :new, :create, :edit, :update ]

          def index
               @events = Event.includes(:event_type, :officers).newest_first
          end

          def new
               @event = Event.new
          end

          def create
               @event = Event.new(event_params)

               if @event.save
                    redirect_to admin_events_path, notice: "Event created."
               else
                    render :new, status: :unprocessable_content
               end
          end

          def edit; end

          def update
               if @event.update(event_params)
                    redirect_to admin_events_path, notice: "Event updated."
               else
                    render :edit, status: :unprocessable_content
               end
          end

          def destroy
               @event.destroy!
               redirect_to admin_events_path, notice: "Event deleted."
          end

       private

            def set_event
                 @event = Event.find(params[:id])
            end

            def load_form_options
                 @event_types = EventType.order(:event_type)
                 @officers = Member.joins(:role)
                                   .where(roles: { role_name: [ "Officer", *Member::ADMIN_ROLES ] })
                                   .order(:first_name, :last_name)
            end

            def event_params
                 params.require(:event).permit(:event_name, :event_time, :event_location, :event_info, :event_type_id,
                                               officer_ids: [])
            end
     end
end
