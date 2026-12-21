require "rails_helper"

RSpec.describe PurgeArchivedSitesJob, type: :job do
  it "hard-deletes sites archived more than one month ago" do
    expired = create(:site, site_name: "Expired archive")
    kept = create(:site, site_name: "Kept archive")
    expired.archive!
    kept.archive!
    Site.unscoped.find(expired.id).update_column(:archived_at, 1.month.ago - 1.day)

    described_class.new.perform

    expect(Site.unscoped.find_by(id: expired.id)).to be_nil
    expect(Site.unscoped.find_by(id: kept.id)).to be_present
  end
end
