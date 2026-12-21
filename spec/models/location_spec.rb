require "rails_helper"

RSpec.describe Location, type: :model do
  # Association test
  it { should have_many(:mangrove_datum).dependent(:destroy) }

  # Validation tests
  it { should validate_presence_of(:name) }
  it { should validate_presence_of(:location_type) }
  it { should validate_presence_of(:iso) }

  describe "#admin_select_label" do
    it "includes the name, type, and iso" do
      location = build(:location, name: "Mangrove", location_type: "wdpa", iso: "TZA")

      expect(location.admin_select_label).to eq("Mangrove (wdpa, TZA)")
    end
  end

  describe ".admin_select_options" do
    it "returns locations sorted by name, type, and iso" do
      create(:location, name: "Seychelles", location_type: "country", iso: "SYC")
      create(:location, name: "Mangrove", location_type: "wdpa", iso: "TZA")
      create(:location, name: "Australia", location_type: "country", iso: "AUS")
      create(:location, name: "Mangrove", location_type: "wdpa", iso: "AUS")

      expect(Location.admin_select_options.map(&:first)).to eq([
        "Australia (country, AUS)",
        "Mangrove (wdpa, AUS)",
        "Mangrove (wdpa, TZA)",
        "Seychelles (country, SYC)"
      ])
    end
  end
end
