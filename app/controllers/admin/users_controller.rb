class Admin::UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_site_admin, except: [ :stop_impersonating ]

  def index
    @users = User.order(:created_at)
  end

  def impersonate
    user = User.find(params[:id])
    if user == current_user
      redirect_to admin_users_path, alert: "You're already signed in as yourself"
      return
    end

    admin = current_user
    bypass_sign_in(user)
    session[:impersonator_id] = admin.id
    redirect_to root_path, notice: "Now viewing as #{user.display_name.presence || user.email}"
  end

  # Reachable while impersonating, when current_user is not a site admin —
  # authorization comes from the impersonator stored in the session.
  def stop_impersonating
    admin = User.find_by(id: session[:impersonator_id])
    unless admin&.site_admin?
      session.delete(:impersonator_id)
      redirect_to root_path, alert: "You're not impersonating anyone"
      return
    end

    bypass_sign_in(admin)
    session.delete(:impersonator_id)
    redirect_to admin_users_path, notice: "Back to your own account"
  end

  private

  def require_site_admin
    redirect_to root_path, alert: "Not authorized" unless current_user.site_admin?
  end
end
