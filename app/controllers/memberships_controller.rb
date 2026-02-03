class MembershipsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_league
  before_action :set_membership, only: [ :update, :destroy ]
  before_action :require_admin

  def update
    new_role = params[:role]

    # Prevent demoting the last admin
    if @membership.admin? && new_role == "member"
      if @league.memberships.admin.count <= 1
        redirect_to members_league_path(@league), alert: "Cannot demote the last admin"
        return
      end
    end

    if @membership.update(role: new_role)
      name = @membership.user.display_name || @membership.user.email
      role_text = new_role == "admin" ? "an admin" : "a member"
      redirect_to members_league_path(@league), notice: "#{name} is now #{role_text}"
    else
      redirect_to members_league_path(@league), alert: @membership.errors.full_messages.join(", ")
    end
  end

  def destroy
    user = @membership.user

    # Prevent removing the last admin
    if @membership.admin? && @league.memberships.admin.count <= 1
      redirect_to members_league_path(@league), alert: "Cannot remove the last admin"
      return
    end

    # Prevent removing yourself (use leave instead)
    if @membership.user_id == current_user.id
      redirect_to members_league_path(@league), alert: "Use 'Leave League' to remove yourself"
      return
    end

    @membership.destroy
    redirect_to members_league_path(@league), notice: "#{user.display_name || user.email} has been removed from the league"
  end

  private

  def set_league
    @league = League.find(params[:league_id])
  end

  def set_membership
    @membership = @league.memberships.find(params[:id])
  end

  def require_admin
    membership = @league.memberships.find_by(user: current_user)
    unless membership&.admin?
      redirect_to @league, alert: "Only admins can manage members"
    end
  end
end
