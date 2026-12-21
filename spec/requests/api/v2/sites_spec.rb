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

  describe "DELETE /api/v2/sites/:id" do
    it "archives the site and hides it from the API" do
      user, landscape = member_landscape
      site = create(:site, landscape: landscape, site_name: "Mistake plot")
      create(:registration_intervention_answer, site: site, question_id: "2.1")

      delete "/api/v2/sites/#{site.id}", headers: auth_headers(user)

      expect(response).to have_http_status(:no_content)
      expect(Site.find_by(id: site.id)).to be_nil
      archived = Site.unscoped.find(site.id)
      expect(archived.archived_at).to be_present
      expect(archived.registration_intervention_answers.count).to eq(1)

      get "/api/v2/sites/#{site.id}", headers: auth_headers(user)
      expect(response).to have_http_status(:not_found)

      get "/api/v2/sites", headers: auth_headers(user)
      expect(response_json.map { |row| row["id"] }).not_to include(site.id)
    end

    it "keeps the archived site name reserved" do
      user, landscape = member_landscape
      site = create(:site, landscape: landscape, site_name: "Reserved plot")
      site.archive!

      post "/api/v2/sites",
        params: {site_name: "Reserved plot", landscape_id: landscape.id},
        headers: auth_headers(user),
        as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "forbids users who are not members of the site landscape" do
      _user, landscape = member_landscape
      outsider = create(:user)
      site = create(:site, landscape: landscape, site_name: "Private plot")

      delete "/api/v2/sites/#{site.id}", headers: auth_headers(outsider)

      expect(response).to have_http_status(:forbidden)
      expect(Site.find(site.id).archived_at).to be_nil
    end
  end

  describe "DELETE /api/v2/sites/:id/answers" do
    it "clears registration and monitoring answers and the site area" do
      user, landscape = member_landscape
      site = create(:site, landscape: landscape, site_name: "Reset plot")
      create(:registration_intervention_answer, site: site, question_id: "1.3", answer_value: {
        "type" => "FeatureCollection",
        "features" => [
          {
            "type" => "Feature",
            "geometry" => {
              "type" => "Polygon",
              "coordinates" => [[[0, 0], [1, 0], [1, 1], [0, 1], [0, 0]]]
            },
            "properties" => {}
          }
        ]
      })
      MonitoringAnswer.create!(
        site: site,
        uuid: SecureRandom.uuid,
        form_type: "managementStatusAndEffectiveness",
        monitoring_date: Date.current,
        question_id: "8.1",
        answer_value: Date.current.to_s
      )

      delete "/api/v2/sites/#{site.id}/answers", headers: auth_headers(user)

      expect(response).to have_http_status(:no_content)
      expect(site.reload.registration_intervention_answers).to be_empty
      expect(site.monitoring_answers).to be_empty
      expect(site.area).to be_nil
      expect(Site.find(site.id)).to eq(site)
    end

    it "does not clear answers for an archived site" do
      user, landscape = member_landscape
      site = create(:site, landscape: landscape, site_name: "Archived plot")
      create(:registration_intervention_answer, site: site, question_id: "2.1")
      site.archive!

      delete "/api/v2/sites/#{site.id}/answers", headers: auth_headers(user)

      expect(response).to have_http_status(:not_found)
      expect(Site.unscoped.find(site.id).registration_intervention_answers.count).to eq(1)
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

  describe "DELETE /api/v3/sites/:id" do
    it "archives the site" do
      user, landscape = member_landscape
      site = create(:site, landscape: landscape, site_name: "V3 plot")

      delete "/api/v3/sites/#{site.id}", headers: auth_headers(user)

      expect(response).to have_http_status(:no_content)
      expect(Site.unscoped.find(site.id).archived_at).to be_present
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
