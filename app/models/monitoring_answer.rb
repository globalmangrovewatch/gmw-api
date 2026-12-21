class MonitoringAnswer < ApplicationRecord
  belongs_to :site, -> { unscope(where: :archived_at) }
end
