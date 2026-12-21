require "rails_helper"

RSpec.describe Site, type: :model do
  it { should belong_to(:landscape) }
  it { should have_many(:registration_intervention_answers).dependent(:destroy) }
  it { should have_many(:monitoring_answers).dependent(:destroy) }

  describe "archiving" do
    it "hides archived sites from the default scope" do
      site = create(:site)
      site.archive!

      expect(described_class.find_by(id: site.id)).to be_nil
      expect(described_class.archived).to include(site)
    end

    it "restores an archived site" do
      site = create(:site)
      site.archive!
      Site.unscoped.find(site.id).restore!

      expect(described_class.find(site.id).archived_at).to be_nil
    end

    it "hard-deletes archives older than one month" do
      recent = create(:site, site_name: "Recent archive")
      expired = create(:site, site_name: "Expired archive")
      recent.archive!
      expired.archive!
      Site.unscoped.find(expired.id).update_column(:archived_at, 1.month.ago - 1.day)

      described_class.purge_expired_archives!

      expect(described_class.unscoped.find_by(id: recent.id)).to be_present
      expect(described_class.unscoped.find_by(id: expired.id)).to be_nil
    end
  end

  describe ".at_organizations" do
    let(:organization) { create(:organization) }
    let!(:site) { create(:site, landscape: create(:landscape, organizations: [organization])) }
    let!(:other_site) { create(:site) }

    it "returns sites at the given organizations" do
      expect(described_class.at_organizations(organization.organization_name)).to eq([site])
    end
  end

  describe ".area_geometry_from_geojson_answer" do
    let(:geojson_answer) do
      {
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
      }
    end

    it "returns geometry for a valid FeatureCollection" do
      expect(described_class.area_geometry_from_geojson_answer(geojson_answer)).to be_present
    end

    it "returns nil when features are missing" do
      expect(described_class.area_geometry_from_geojson_answer({"type" => "FeatureCollection"})).to be_nil
    end

    it "returns geometry for 3D coordinates" do
      answer = geojson_answer.deep_dup
      answer["features"][0]["geometry"]["coordinates"] = [[[0, 0, 0], [1, 0, 0], [1, 1, 0], [0, 1, 0], [0, 0, 0]]]

      expect(described_class.area_geometry_from_geojson_answer(answer)).to be_present
    end
  end

  describe ".with_registration_intervention_answer" do
    let(:answer) do
      create :registration_intervention_answer,
        question_id: "6.2",
        answer_value: {
          "selectedValues" => ["Vegetation clearance and suppression"], "isOtherChecked" => true, "otherValue" => "test"
        }
    end
    let(:other_answer) do
      create :registration_intervention_answer,
        question_id: "6.2",
        answer_value: {
          "selectedValues" => ["Remove debris"], "isOtherChecked" => true, "otherValue" => "test"
        }
    end
    let!(:site) { create :site, registration_intervention_answers: [answer] }
    let!(:other_site) { create :site, registration_intervention_answers: [other_answer] }

    it "returns sites with the given answer" do
      expect(described_class.with_registration_intervention_answer(answer.question_id, ["Vegetation clearance and suppression"]))
        .to eq([site])
    end
  end
end
