class Round < ApplicationRecord
  belongs_to :league
  has_many :submissions, dependent: :destroy
  has_many :messages, as: :messageable, dependent: :destroy

  enum :status, { pending: 0, submission: 1, voting: 2, completed: 3 }

  validates :theme, presence: true
  validates :round_number, presence: true, uniqueness: { scope: :league_id }

  scope :active, -> { where(status: [ :submission, :voting ]) }
  scope :by_round_number, -> { order(round_number: :asc) }

  def submission_phase?
    submission? && (submission_deadline.nil? || Time.current < submission_deadline)
  end

  def voting_phase?
    voting? && (voting_deadline.nil? || Time.current < voting_deadline)
  end

  def reveal_submitters?
    completed?
  end
end
