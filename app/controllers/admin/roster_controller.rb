class Admin::RosterController < ApplicationController
  SORTABLE_COLUMNS = %w[first_name last_name email role major classification].freeze

  def index
    @members = Member.all
    @members = @members.where("first_name LIKE ? OR last_name LIKE ?",
                              "%#{params[:name]}%", "%#{params[:name]}%") if params[:name].present?
    @members = @members.where(major: params[:major])                      if params[:major].present?
    @members = @members.where(classification: params[:classification])    if params[:classification].present?
    @members = @members.where(role: params[:role])                        if params[:role].present?
    sort_column = SORTABLE_COLUMNS.include?(params[:sort]) ? params[:sort] : "last_name"
    @members = @members.order(sort_column)
  end
end
