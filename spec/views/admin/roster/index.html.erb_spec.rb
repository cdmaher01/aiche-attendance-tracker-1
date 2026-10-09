require 'rails_helper'

RSpec.describe "admin/roster/index", type: :view do
  let!(:member1) { Member.create!(first_name: "Jane", last_name: "Doe",
                                  email: "jane@tamu.edu", role: "Member",
                                  classification: "Junior", major: "CHEN") }
  let!(:member2) { Member.create!(first_name: "John", last_name: "Smith",
                                  email: "john@tamu.edu", role: "Officer",
                                  classification: "Senior", major: "MEEN") }

  before { assign(:members, Member.all) }

  # AC-26.1
  it "T-26.1: displays the roster heading" do
    render
    expect(rendered).to include("Member Roster")
  end

  # AC-26.1
  it "T-26.1: displays member names" do
    render
    expect(rendered).to include("Doe")
    expect(rendered).to include("Smith")
  end

  # AC-26.1
  it "T-26.1: displays member emails" do
    render
    expect(rendered).to include("jane@tamu.edu")
    expect(rendered).to include("john@tamu.edu")
  end

  # AC-26.1
  it "T-26.1: displays member roles" do
    render
    expect(rendered).to include("Member")
    expect(rendered).to include("Officer")
  end

  # AC-26.1
  it "T-26.1: displays member majors" do
    render
    expect(rendered).to include("CHEN")
    expect(rendered).to include("MEEN")
  end

  # AC-26.1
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

  # AC-26.2
  it "T-26.2: renders sortable column headers" do
    render
    expect(rendered).to include("Last Name")
    expect(rendered).to include("First Name")
    expect(rendered).to include("Major")
    expect(rendered).to include("Classification")
  end
end