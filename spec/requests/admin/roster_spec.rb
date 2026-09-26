require 'rails_helper'

RSpec.describe "Admin::Rosters", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/admin/roster/index"
      expect(response).to have_http_status(:success)
    end
  end

end
