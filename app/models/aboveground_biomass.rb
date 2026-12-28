class AbovegroundBiomass < ApplicationRecord
  belongs_to :location
  enum indicator: {
    total: "total", avg: "avg",
    "0-50": "0-50", "50-100": "50-100",
    "100-150": "100-150", "150-200": "150-200",
    "200-250": "200-250", "250-350": "250-350",
    "350-": "350-"
  }

  validates :indicator, presence: true
end
