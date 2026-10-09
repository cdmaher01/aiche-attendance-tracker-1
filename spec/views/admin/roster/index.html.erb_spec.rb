require 'rails_helper'

RSpec.describe "admin/roster/index", type: :view do
     let!(:member1) {
 Member.create!(first_name: "Jane", last_name: "Doe",   email: "jane@example.com", role: "member",
classification: "Junior", major: "CHEN") }
     let!(:member2) {
    Member.create!(first_name: "John", last_name: "Smith", email: "john@example.com", role: "officer",
classification: "Senior", major: "MEEN") }

     before { assign(:members, Member.all) }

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
