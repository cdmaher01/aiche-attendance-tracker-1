require 'rails_helper'

RSpec.describe "admin/roster/index", type: :view do
     let!(:member1) { Member.create!(first_name: "Jane", last_name: "Doe",
                                     email: "jane@tamu.edu", role: "Member",
                                     classification: "Junior", major: "CHEN") }
     let!(:member2) { Member.create!(first_name: "John", last_name: "Smith",
                                     email: "john@tamu.edu", role: "Officer",
                                     classification: "Senior", major: "MEEN") }

     # US-13: the view also needs the current filters and the role/major dropdown options.
     before do
          assign(:members, Member.includes(:role).all)
          assign(:filters, {}.with_indifferent_access)
          assign(:roles, Role.in_roster_order.pluck(:role_name))
          assign(:majors, Member.where.not(major: nil).distinct.order(:major).pluck(:major))
     end

     # AC-26.1
     it "T-26.1: displays the roster heading" do
          render
          expect(rendered).to include("Member Roster")
     end

     it "T-26.1: displays member names" do
          render
          expect(rendered).to include("Doe")
          expect(rendered).to include("Smith")
     end

     it "T-26.1: displays member emails" do
          render
          expect(rendered).to include("jane@tamu.edu")
          expect(rendered).to include("john@tamu.edu")
     end

     it "T-26.1: displays member roles" do
          render
          expect(rendered).to include("Member")
          expect(rendered).to include("Officer")
     end

     it "T-26.1: displays member majors" do
          render
          expect(rendered).to include("CHEN")
          expect(rendered).to include("MEEN")
     end

     it "T-26.1: displays member classifications" do
          render
          expect(rendered).to include("Junior")
          expect(rendered).to include("Senior")
     end

     # AC-26.2
     it "T-26.2: renders a filter form" do
          render
          expect(rendered).to have_selector("form")
     end

     # Column labels follow the US-13 roster view ("Last name", not "Last Name").
     it "T-26.2: renders sortable column headers" do
          render
          expect(rendered).to include("Last name")
          expect(rendered).to include("First name")
          expect(rendered).to include("Major")
          expect(rendered).to include("Classification")
     end
end
