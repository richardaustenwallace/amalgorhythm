class VotesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_round
  before_action :require_membership
  before_action :require_voting_phase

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

  def points_remaining
    total = @league.points_per_voter
    used = current_user.votes.joins(:submission)
                       .where(submissions: { round_id: @round.id })
                       .sum(:points)
    total - used
  end
end
