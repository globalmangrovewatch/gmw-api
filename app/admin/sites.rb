ActiveAdmin.register Site do
  menu priority: 4, label: "Sites"

  actions :index, :show

  scope :all, default: true
  scope :archived

  filter :site_name
  filter :training
  filter :archived_at
  filter :created_at

  index do
    id_column
    column :site_name
    column :landscape
    column :training
    column :archived_at
    column :created_at
    actions defaults: false do |site|
      item "View", admin_site_path(site)
      if site.archived?
        item "Restore", restore_admin_site_path(site), method: :put
        item "Delete permanently", destroy_permanently_admin_site_path(site), method: :delete, data: {confirm: "Permanently delete this archived site?"}
      end
    end
  end

  show do
    attributes_table do
      row :id
      row :site_name
      row :landscape
      row :training
      row :archived_at
      row :created_at
      row :updated_at
    end
  end

  action_item :restore, only: :show, if: proc { resource.archived? } do
    link_to "Restore", restore_admin_site_path(resource), method: :put
  end

  action_item :destroy_permanently, only: :show, if: proc { resource.archived? } do
    link_to "Delete permanently", destroy_permanently_admin_site_path(resource), method: :delete, data: {confirm: "Permanently delete this archived site?"}
  end

  member_action :restore, method: :put do
    resource.restore!
    redirect_to admin_site_path(resource), notice: "Site restored."
  end

  member_action :destroy_permanently, method: :delete do
    unless resource.archived?
      redirect_to admin_site_path(resource), alert: "Only archived sites can be permanently deleted."
      return
    end

    resource.destroy!
    redirect_to admin_sites_path, notice: "Site permanently deleted."
  end

  controller do
    def scoped_collection
      Site.unscoped.includes(:landscape)
    end

    def find_resource
      Site.unscoped.find(params[:id])
    end
  end
end
