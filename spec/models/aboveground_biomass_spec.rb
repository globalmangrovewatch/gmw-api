require "rails_helper"

RSpec.describe AbovegroundBiomass, type: :model do
  it { should validate_presence_of(:indicator) }

  it "accepts the current indicator categories" do
    expect(described_class.indicators.keys).to eq(%w[total avg 0-50 50-100 100-150 150-200 200-250 250-350 350-])
  end
end
