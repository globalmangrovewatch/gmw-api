require "rails_helper"

RSpec.describe "Sites", type: :request do
  describe "POST /api/v2/sites" do
    it "stores a site created in training mode" do
      user, landscape = member_landscape

      post "/api/v2/sites",
        params: {site_name: "Practice plot", landscape_id: landscape.id, training: true},
        headers: auth_headers(user),
        as: :json

      expect(response).to have_http_status(:ok)
      site = Site.find(response_json["id"])
      expect(site.training).to be(true)
      expect(response_json).to include(
        "site_name" => "Practice plot",
        "landscape_id" => landscape.id,
        "training" => true
      )
    end

    it "stores training as false when the flag is omitted or false" do
      user, landscape = member_landscape

      post "/api/v2/sites",
        params: {site_name: "Real plot", landscape_id: landscape.id},
        headers: auth_headers(user),
        as: :json

      expect(response).to have_http_status(:ok)
      expect(Site.find(response_json["id"]).training).to be(false)
      expect(response_json["training"]).to be(false)

      post "/api/v2/sites",
        params: {site_name: "Another real plot", landscape_id: landscape.id, training: false},
        headers: auth_headers(user),
        as: :json

      expect(Site.find(response_json["id"]).training).to be(false)
    end
  end

  describe "PATCH /api/v2/sites/:id" do
    it "does not change whether the site was created in training mode" do
      user, landscape = member_landscape
      site = create(:site, landscape: landscape, site_name: "Practice plot", training: true)

      patch "/api/v2/sites/#{site.id}",
        params: {id: site.id, site_name: "Renamed plot", landscape_id: landscape.id, training: false},
        headers: auth_headers(user),
        as: :json

      expect(response).to have_http_status(:ok)
      expect(site.reload.training).to be(true)
      expect(site.site_name).to eq("Renamed plot")
      expect(response_json["training"]).to be(true)
    end
  end

  describe "GET /api/v2/sites" do
    it "returns the training flag" do
      user, landscape = member_landscape
      training_site = create(:site, landscape: landscape, site_name: "Practice plot", training: true)
      real_site = create(:site, landscape: landscape, site_name: "Real plot", training: false)

      get "/api/v2/sites", headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      by_id = response_json.index_by { |row| row["id"] }
      expect(by_id[training_site.id]["training"]).to be(true)
      expect(by_id[real_site.id]["training"]).to be(false)
    end
  end

  describe "POST /api/v3/sites" do
    it "stores the training flag the same way" do
      user, landscape = member_landscape

      post "/api/v3/sites",
        params: {site_name: "Practice plot", landscape_id: landscape.id, training: true},
        headers: auth_headers(user),
        as: :json

      expect(response).to have_http_status(:ok)
      expect(Site.find(response_json["id"]).training).to be(true)
      expect(response_json["training"]).to be(true)
    end
  end

  def member_landscape
    user = create(:user)
    organization = create(:organization)
    OrganizationsUsers.create!(organization: organization, user: user, role: "org-user")
    landscape = create(:landscape, organizations: [organization])
    [user, landscape]
  end

  def auth_headers(user)
    token = Warden::JWTAuth::UserEncoder.new.call(user, :user, nil).first
    {"Authorization" => "Bearer #{token}"}
  end
end
