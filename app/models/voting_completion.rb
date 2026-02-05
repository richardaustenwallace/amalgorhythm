class VotingCompletion < ApplicationRecord
  belongs_to :user
  belongs_to :round

  validates :user_id, uniqueness: { scope: :round_id }
end
