require 'rails_helper'

RSpec.describe "admin/roster/index", type: :view do
     let!(:member1) do
          Member.create!(first_name: "Jane", last_name: "Doe", email: "jane@example.com",
                         role: "member", classification: "Junior", major: "CHEN")
     end
     let!(:member2) do
          Member.create!(first_name: "John", last_name: "Smith", email: "john@example.com",
                         role: "officer", classification: "Senior", major: "MEEN")
     end

     # US-13: the view also needs the current filters and the role/major dropdown options.
     before do
          assign(:members, Member.includes(:role).all)
          assign(:filters, {}.with_indifferent_access)
          assign(:roles, Role.in_roster_order.pluck(:role_name))
          assign(:majors, Member.where.not(major: nil).distinct.order(:major).pluck(:major))
     end

     it "displays the roster heading" do
          render
          expect(rendered).to include("Member Roster")
     end

     it "displays member names" do
          render
          expect(rendered).to include("Doe")
          expect(rendered).to include("Smith")
     end

     it "displays member emails" do
          render
          expect(rendered).to include("jane@example.com")
          expect(rendered).to include("john@example.com")
     end

     it "displays member roles" do
          render
          expect(rendered).to include("member")
          expect(rendered).to include("officer")
     end

     it "displays member majors" do
          render
          expect(rendered).to include("CHEN")
          expect(rendered).to include("MEEN")
     end

     it "displays member classifications" do
          render
          expect(rendered).to include("Junior")
          expect(rendered).to include("Senior")
     end

     it "renders a filter form" do
          render
          expect(rendered).to have_selector("form")
     end
end