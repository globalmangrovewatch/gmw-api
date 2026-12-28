require "rails_helper"

RSpec.describe BlueCarbon, type: :model do
  it { should validate_presence_of(:indicator) }
  it { should validate_presence_of(:unit) }

  it "accepts the current indicator categories" do
    expect(described_class.indicators.keys).to eq(
      %w[agb soc toc 0-700 700-1100 1100-1400 1400-1600 1600-1800 1800-2100 2100- 0-250 250-350 350-400 400-450 450-500 500-600 600-]
    )
  end

  it "accepts the current units" do
    expect(described_class.units.keys).to eq(%w[CO2e total_carbon])
  end
end
