require "rails_helper"

RSpec.describe TreeHeight, type: :model do
  it { should validate_presence_of(:indicator) }

  it "accepts the current indicator categories" do
    expect(described_class.indicators.keys).to eq(%w[0-5 5-10 10-15 15-20 20-25 25-30 30- avg])
  end
end
