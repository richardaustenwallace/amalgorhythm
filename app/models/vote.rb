class Vote < ApplicationRecord
  belongs_to :submission
  belongs_to :user

  validates :points, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :user_id, uniqueness: { scope: :submission_id, message: "has already voted on this submission" }
  validate :cannot_vote_for_own_submission
  validate :within_points_budget

  after_save :update_submission_points
  after_destroy :update_submission_points

  private

  def cannot_vote_for_own_submission
    if submission && submission.user_id == user_id
      errors.add(:base, "You cannot vote for your own submission")
    end
  end

  def within_points_budget
    return unless submission && user

    round = submission.round
    league = round.league
    total_budget = league.points_per_voter

    # Calculate points used by other votes (excluding self if updating)
    other_votes_points = user.votes.joins(:submission)
                             .where(submissions: { round_id: round.id })
                             .where.not(id: id)
                             .sum(:points)

    if other_votes_points + points > total_budget
      errors.add(:points, "would exceed your budget of #{total_budget}")
    end
  end

  def update_submission_points
    submission&.recalculate_points!
  end
end
