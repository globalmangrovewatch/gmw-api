require "rails_helper"

RSpec.describe "Admin widget categories", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:admin_user) { AdminUser.create!(email: "admin@example.com", password: "password123", role: :super_admin) }

  before do
    sign_in admin_user
  end

  it "offers the current blue carbon indicators and units" do
    get new_admin_blue_carbon_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("0-700")
    expect(response.body).to include("600-")
    expect(response.body).to include("CO2e")
    expect(response.body).to include("total_carbon")
  end

  it "offers the current tree height indicators" do
    get new_admin_tree_height_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("20-25")
    expect(response.body).to include("30-")
    expect(response.body).not_to include("20-65")
  end

  it "offers the current aboveground biomass indicators" do
    get new_admin_aboveground_biomass_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("150-200")
    expect(response.body).to include("350-")
    expect(response.body).not_to include("150-250")
    expect(response.body).not_to include("250-1500")
  end
end
