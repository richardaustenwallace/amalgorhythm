class VotesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_round
  before_action :require_membership
  before_action :require_voting_phase
  before_action :require_not_submitted, only: [:create]

  def create
    submission = @round.submissions.find(params[:submission_id])

    # Validate not own submission
    if submission.user_id == current_user.id
      render json: { error: "Cannot vote for your own submission" }, status: :unprocessable_entity
      return
    end

    points = params[:points].to_i

    # Find or initialize vote
    @vote = Vote.find_or_initialize_by(user: current_user, submission: submission)
    @vote.points = points

    if @vote.save
      render json: {
        success: true,
        points_remaining: points_remaining,
        submission_id: submission.id,
        points_given: points
      }
    else
      render json: { error: @vote.errors.full_messages.join(", ") }, status: :unprocessable_entity
    end
  end

  def submit
    if voting_submitted?
      render json: { error: "Votes already submitted" }, status: :unprocessable_entity
      return
    end

    if points_remaining > 0
      render json: { error: "Must distribute all points before submitting" }, status: :unprocessable_entity
      return
    end

    VotingCompletion.create!(user: current_user, round: @round, completed_at: Time.current)
    render json: { success: true, message: "Votes submitted successfully" }
  end

  private

  def set_round
    @round = Round.find(params[:round_id])
    @league = @round.league
  end

  def require_membership
    unless @league.members.include?(current_user)
      render json: { error: "Must be a member" }, status: :forbidden
    end
  end

  def require_voting_phase
    unless @round.voting?
      render json: { error: "Voting is not open" }, status: :forbidden
    end
  end

  def require_not_submitted
    if voting_submitted?
      render json: { error: "Votes already submitted and locked" }, status: :forbidden
    end
  end

  def voting_submitted?
    VotingCompletion.exists?(user: current_user, round: @round)
  end

  def points_remaining
    total = @league.points_per_voter
    used = current_user.votes.joins(:submission)
                       .where(submissions: { round_id: @round.id })
                       .sum(:points)
    total - used
  end
end
