require "rails_helper"

RSpec.describe "Admin sites", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:admin_user) { AdminUser.create!(email: "admin@example.com", password: "password123", role: :super_admin) }

  before do
    sign_in admin_user
  end

  it "lists archived sites" do
    site = create(:site, site_name: "Archived plot")
    site.archive!

    get admin_sites_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Archived plot")
  end

  it "restores an archived site" do
    site = create(:site, site_name: "Restorable plot")
    site.archive!

    put restore_admin_site_path(site)

    expect(response).to redirect_to(admin_site_path(site))
    expect(Site.find(site.id).archived_at).to be_nil
  end

  it "permanently deletes an archived site and frees the name" do
    landscape = create(:landscape)
    site = create(:site, landscape: landscape, site_name: "Reusable plot")
    site.archive!

    delete destroy_permanently_admin_site_path(site)

    expect(response).to redirect_to(admin_sites_path)
    expect(Site.unscoped.find_by(id: site.id)).to be_nil

    replacement = Site.create!(site_name: "Reusable plot", landscape: landscape)
    expect(replacement).to be_persisted
  end
end
