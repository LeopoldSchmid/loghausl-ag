require 'rails_helper'

RSpec.describe "TrainingCycles", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/training_cycles/index"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /new" do
    it "returns http success" do
      get "/training_cycles/new"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /create" do
    it "returns http success" do
      get "/training_cycles/create"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /show" do
    it "returns http success" do
      get "/training_cycles/show"
      expect(response).to have_http_status(:success)
    end
  end

end
