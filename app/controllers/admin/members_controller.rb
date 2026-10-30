class Admin::MembersController < Admin::BaseController
     before_action :set_member, only: [ :edit, :update, :destroy ]

     def new
          @member = Member.new
     end

     def create
          @member = Member.new(member_params)
          @member.role = "Member"
          if @member.save
               redirect_to admin_roster_index_path, notice: "Member created successfully."
          else
               render :new, status: :unprocessable_entity
          end
     end

     def edit
     end

     def update
          if @member.update(member_params)
               redirect_to admin_roster_index_path, notice: "Member updated successfully."
          else
               render :edit, status: :unprocessable_entity
          end
     end

     def destroy
          @member.destroy
          redirect_to admin_roster_index_path, notice: "Member deleted successfully."
     end

  private

       def set_member
            @member = Member.find(params[:id])
       end

       def member_params
            params.require(:member).permit(
              :first_name,
              :last_name,
              :email,
              :classification,
              :major
            )
       end
end
