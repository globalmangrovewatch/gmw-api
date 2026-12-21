require "rails_helper"

RSpec.describe "Admin location resources", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:admin_user) { AdminUser.create!(email: "admin@example.com", password: "password123", role: :super_admin) }

  before do
    sign_in admin_user
  end

  it "lists locations sorted by name with type and iso on the new form" do
    create(:location, name: "Seychelles", location_type: "country", iso: "SYC")
    create(:location, name: "Australia", location_type: "country", iso: "AUS")
    create(:location, name: "Mangrove", location_type: "wdpa", iso: "TZA")

    get new_admin_location_resource_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("searchable-select")
    expect(response.body).to include("Australia (country, AUS)")
    expect(response.body).to include("Mangrove (wdpa, TZA)")
    expect(response.body).to include("Seychelles (country, SYC)")
    expect(response.body.index("Australia (country, AUS)")).to be < response.body.index("Mangrove (wdpa, TZA)")
    expect(response.body.index("Mangrove (wdpa, TZA)")).to be < response.body.index("Seychelles (country, SYC)")
  end
end
