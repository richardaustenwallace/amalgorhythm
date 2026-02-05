class RoundsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_league, only: [ :new, :create ]
  before_action :set_round, only: [ :show, :search, :create_playlist ]
  before_action :require_membership, only: [ :show, :search ]
  before_action :require_admin, only: [ :new, :create ]
  before_action :require_round_admin, only: [ :create_playlist ]

  def show
    @league = @round.league
    @submissions = @round.submissions.includes(:user, :votes)
    @my_submission = @round.submissions.find_by(user: current_user)
    @search_results = []
    @membership = @league.memberships.find_by(user: current_user)
    @is_admin = @membership&.admin?

    # For voting phase, calculate remaining points and existing votes
    if @round.voting?
      @my_votes = current_user.votes.joins(:submission)
                              .where(submissions: { round_id: @round.id })
                              .pluck("submissions.id", :points)
                              .to_h
      @points_remaining = @league.points_per_voter - @my_votes.values.sum
      @votes_submitted = VotingCompletion.exists?(user: current_user, round: @round)
    end
  end

  def search
    @league = @round.league
    @submissions = @round.submissions.includes(:user, :votes)
    @my_submission = @round.submissions.find_by(user: current_user)
    @query = params[:q]
    @search_results = []

    if @query.present?
      @search_results = YoutubeService.new.search(@query)
    end

    respond_to do |format|
      format.turbo_stream
      format.html { render :show }
    end
  end

  def new
    @round = @league.rounds.build
    @round.round_number = (@league.rounds.maximum(:round_number) || 0) + 1
  end

  def create
    @round = @league.rounds.build(round_params)
    @round.round_number ||= (@league.rounds.maximum(:round_number) || 0) + 1

    if @round.save
      redirect_to league_round_path(@league, @round), notice: "Round created successfully!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def create_playlist
    if @round.youtube_playlist_id.present?
      redirect_to @round, notice: "Playlist already exists."
      return
    end

    @round.create_youtube_playlist

    if @round.youtube_playlist_id.present?
      redirect_to @round, notice: "YouTube playlist created successfully!"
    else
      redirect_to @round, alert: "Failed to create YouTube playlist. Check logs for details."
    end
  end

  private

  def set_league
    @league = League.find(params[:league_id])
  end

  def set_round
    @round = Round.find(params[:id])
  end

  def require_membership
    unless @round.league.members.include?(current_user)
      redirect_to leagues_path, alert: "You must be a member of this league"
    end
  end

  def require_admin
    membership = @league.memberships.find_by(user: current_user)
    unless membership&.admin?
      redirect_to @league, alert: "Only admins can create rounds"
    end
  end

  def require_round_admin
    membership = @round.league.memberships.find_by(user: current_user)
    unless membership&.admin?
      redirect_to @round, alert: "Only admins can manage playlists"
    end
  end

  def round_params
    params.require(:round).permit(:theme, :description, :status, :submission_deadline, :voting_deadline)
  end
end
