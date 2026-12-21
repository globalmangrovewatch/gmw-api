class Landscape < ApplicationRecord
  has_many :sites
  has_many :landscape_organization_invitations, dependent: :destroy
  has_and_belongs_to_many :organizations

  before_destroy :destroy_archived_sites

  private

  def destroy_archived_sites
    Site.archived.where(landscape_id: id).find_each(&:destroy!)
  end
end
