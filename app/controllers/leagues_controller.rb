class LeaguesController < ApplicationController
  before_action :authenticate_user!, except: [ :join_via_code ]
  before_action :set_league, only: [ :show, :edit, :update, :destroy, :join, :leave, :chat, :members ]
  before_action :require_membership, only: [ :chat ]
  before_action :require_admin, only: [ :edit, :update, :destroy, :members ]

  def index
    @my_leagues = current_user.leagues.includes(:creator, :members)
    @public_leagues = League.publicly_visible
                            .where.not(id: @my_leagues.pluck(:id))
                            .includes(:creator, :members)
                            .limit(10)

    # Handle invite code from query param
    if params[:invite_code].present?
      league = League.find_by(invite_code: params[:invite_code].upcase)
      if league
        redirect_to league, notice: "Enter the league to join with code #{params[:invite_code]}"
        nil
      else
        flash.now[:alert] = "Invalid invite code"
      end
    end
  end

  def join_via_code
    league = League.find_by(invite_code: params[:invite_code].upcase)

    if league.nil?
      redirect_to leagues_path, alert: "Invalid invite code"
      return
    end

    # If not logged in, store the invite URL and redirect to sign in
    unless user_signed_in?
      store_location_for(:user, join_via_code_path(params[:invite_code]))
      redirect_to new_user_session_path, notice: "Sign in or create an account to join #{league.name}"
      return
    end

    if league.memberships.exists?(user: current_user)
      redirect_to league, notice: "You're already a member of this league"
    else
      league.memberships.create!(user: current_user, role: :member)
      redirect_to league, notice: "Welcome to #{league.name}!"
    end
  end

  def show
    @membership = @league.memberships.find_by(user: current_user)
    @is_member = @membership.present?
    @is_admin = @membership&.admin?
    @leaderboard = @league.memberships.includes(:user).order(total_points: :desc).limit(10)
    @current_round = @league.current_round
    @rounds = @league.rounds.by_round_number
    @message_count = @league.messages.count if @is_member
  end

  def chat
    @messages = @league.messages.includes(:user).order(created_at: :desc).limit(100).reverse
  end

  def members
    @memberships = @league.memberships.includes(:user).order(:role, :created_at)
    @admin_count = @league.memberships.admin.count
  end

  def new
    @league = League.new
  end

  def create
    @league = current_user.created_leagues.build(league_params)

    if @league.save
      # Creator automatically becomes an admin member
      @league.memberships.create!(user: current_user, role: :admin)
      redirect_to @league, notice: "League created successfully!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @league.update(league_params)
      redirect_to @league, notice: "League updated successfully!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @league.destroy
    redirect_to leagues_path, notice: "League deleted"
  end

  def join
    if @league.memberships.exists?(user: current_user)
      redirect_to @league, alert: "You're already a member of this league"
      return
    end

    # Check invite code for private leagues
    if !@league.public? && params[:invite_code] != @league.invite_code
      redirect_to leagues_path, alert: "Invalid invite code"
      return
    end

    @league.memberships.create!(user: current_user, role: :member)
    redirect_to @league, notice: "Welcome to #{@league.name}!"
  end

  def leave
    membership = @league.memberships.find_by(user: current_user)

    if membership.nil?
      redirect_to leagues_path, alert: "You're not a member of this league"
    elsif membership.admin? && @league.memberships.admin.count == 1
      redirect_to @league, alert: "You can't leave - you're the only admin. Delete the league or promote another admin first."
    else
      membership.destroy
      redirect_to leagues_path, notice: "You've left #{@league.name}"
    end
  end

  private

  def set_league
    @league = League.find(params[:id])
  end

  def require_membership
    unless @league.members.include?(current_user)
      redirect_to @league, alert: "You must be a member of this league"
    end
  end

  def require_admin
    membership = @league.memberships.find_by(user: current_user)
    unless membership&.admin?
      redirect_to @league, alert: "You must be an admin to do that"
    end
  end

  def league_params
    params.require(:league).permit(:name, :description, :public, :points_per_voter, :bonus_for_winner)
  end
end
