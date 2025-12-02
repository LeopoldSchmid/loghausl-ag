require 'rails_helper'

RSpec.describe "LoggedSets", type: :request do
  describe "GET /create" do
    it "returns http success" do
      get "/logged_sets/create"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /destroy" do
    it "returns http success" do
      get "/logged_sets/destroy"
      expect(response).to have_http_status(:success)
    end
  end

end
