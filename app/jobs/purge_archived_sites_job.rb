class PurgeArchivedSitesJob < ApplicationJob
  queue_as :default

  def perform
    Site.purge_expired_archives!
  end
end
