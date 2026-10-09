require "rails_helper"

# Unit tests for the Member logic that login (AC-4.1, AC-23.2), privileges (AC-4.3),
# and the admin member table (AC-23.3) depend on.
RSpec.describe Member, type: :model do
     describe "#admin?" do
          # T-MEM-1 (sunny): Every role in ADMIN_ROLES is treated as an administrator.
          it "is true for each admin role" do
               Member::ADMIN_ROLES.each { |role| expect(Member.new(role: role)).to be_admin }
          end

          # T-MEM-2 (rainy): Officer, Member, wrong-case, blank, and missing roles never get admin privileges.
          it "is false for non-admin, misspelled, and missing roles" do
               [ "Officer", "Member", "president", "", nil ].each { |role|
       expect(Member.new(role: role)).not_to be_admin }
          end
     end

     describe "email normalization" do
          # T-MEM-3 (sunny): Emails are saved trimmed and lowercase so they match what Google returns.
          it "stores emails lowercase and trimmed" do
               member = create_member(email: "  Sofia@Example.COM ")

               expect(member.reload.email).to eq("sofia@example.com")
          end

          # T-MEM-4 (rainy): The same email with different capitalization can't be registered twice.
          it "treats differently-cased emails as duplicates" do
               create_member(email: "sofia@example.com")
               duplicate = Member.new(first_name: "S", last_name: "M", email: "SOFIA@example.com")

               expect(duplicate).not_to be_valid
               expect(duplicate.errors[:email]).to include("has already been taken")
          end
     end

     describe ".find_for_google" do
          let!(:member) { create_member(email: "sofia@example.com") }

          def google_auth(email) = OmniAuth::AuthHash.new(info: { email: email })

          # T-MEM-5 (sunny): A verified Google email that is registered returns that member.
          it "finds the member for a registered email" do
               expect(Member.find_for_google(google_auth("sofia@example.com"))).to eq(member)
          end

          # T-MEM-6 (sunny): The lookup ignores capitalization and surrounding spaces.
          it "matches emails case-insensitively" do
               expect(Member.find_for_google(google_auth(" SOFIA@Example.com "))).to eq(member)
          end

          # T-MEM-7 (rainy): An unregistered email returns nil, so the login is refused.
          it "returns nil for an unregistered email" do
               expect(Member.find_for_google(google_auth("stranger@gmail.com"))).to be_nil
          end

          # T-MEM-8 (rainy): Missing auth data or a missing email returns nil instead of raising an error.
          it "returns nil when Google sends no auth data or no email" do
               expect(Member.find_for_google(nil)).to be_nil
               expect(Member.find_for_google(google_auth(nil))).to be_nil
          end
     end

     describe "#full_name" do
          # T-MEM-9 (sunny): full_name joins first and last name for the admin member table.
          it "combines first and last name" do
               expect(Member.new(first_name: "Maya",
last_name: "Patel").full_name).to eq("Maya Patel")
          end
     end
end
