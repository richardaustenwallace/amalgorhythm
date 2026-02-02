class Vote < ApplicationRecord
  belongs_to :submission
  belongs_to :user

  validates :points, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :user_id, uniqueness: { scope: :submission_id, message: "has already voted on this submission" }
  validate :cannot_vote_for_own_submission

  after_save :update_submission_points
  after_destroy :update_submission_points

  private

  def cannot_vote_for_own_submission
    if submission && submission.user_id == user_id
      errors.add(:base, "You cannot vote for your own submission")
    end
  end

  def update_submission_points
    submission&.recalculate_points!
  end
end
