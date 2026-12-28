class BlueCarbon < ApplicationRecord
  belongs_to :location

  enum indicator: {
    agb: "agb", soc: "soc", toc: "toc",
    "0-700": "0-700", "700-1100": "700-1100",
    "1100-1400": "1100-1400", "1400-1600": "1400-1600",
    "1600-1800": "1600-1800", "1800-2100": "1800-2100",
    "2100-": "2100-",
    "0-250": "0-250", "250-350": "250-350",
    "350-400": "350-400", "400-450": "400-450",
    "450-500": "450-500", "500-600": "500-600",
    "600-": "600-"
  }
  enum unit: {CO2e: "CO2e", total_carbon: "total_carbon"}

  validates :indicator, :unit, presence: true
end
