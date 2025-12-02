require 'rails_helper'

RSpec.describe "WorkoutLogs", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/workout_logs/index"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /new" do
    it "returns http success" do
      get "/workout_logs/new"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /create" do
    it "returns http success" do
      get "/workout_logs/create"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /show" do
    it "returns http success" do
      get "/workout_logs/show"
      expect(response).to have_http_status(:success)
    end
  end

end
