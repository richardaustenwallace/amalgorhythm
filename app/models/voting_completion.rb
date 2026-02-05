class VotingCompletion < ApplicationRecord
  belongs_to :user
  belongs_to :round

  validates :user_id, uniqueness: { scope: :round_id }

  after_create :check_all_votes_submitted

  private

  def check_all_votes_submitted
    return unless round.voting?

    league = round.league
    members_who_submitted = round.submissions.pluck(:user_id)

    # Only members who submitted a song need to vote
    voters_needed = members_who_submitted.count
    votes_submitted = round.voting_completions.count

    if votes_submitted >= voters_needed
      round.finalize_results!
    end
  end
end
