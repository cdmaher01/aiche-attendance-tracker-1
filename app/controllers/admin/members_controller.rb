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
    if @member.role.role_name != "Member" && current_member.role.role_name != "President"
      redirect_to admin_roster_index_path, notice: "Only the President can edit Officers."
    end
  end

  def update
    if @member.update(member_params)
      redirect_to admin_roster_index_path, notice: "Member updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @member.role.role_name != "Member" && current_member.role.role_name != "President"
      redirect_to admin_roster_index_path, notice: "Only the President can delete Officers"
    end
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
