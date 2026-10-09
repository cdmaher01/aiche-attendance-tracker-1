class Admin::RosterController < ApplicationController
     SORTABLE_COLUMNS = %w[first_name last_name email major classification].freeze

     def index
          @members = Member.includes(:role)
          @members = @members.where("first_name LIKE ? OR last_name LIKE ?",
                                    "%#{params[:name]}%", "%#{params[:name]}%") if params[:name].present?
          @members = @members.where(major: params[:major])                      if params[:major].present?
          @members = @members.where(classification: params[:classification])    if params[:classification].present?
          @members = @members.joins(:role).where(roles: { role_name: params[:role] }) if params[:role].present?
          sort_column = SORTABLE_COLUMNS.include?(params[:sort]) ? params[:sort] : "last_name"
          @members = params[:sort] == "role" ? @members.joins(:role).order("roles.role_name") : @members.order(sort_column)
     end
end
