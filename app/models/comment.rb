class Comment < ApplicationRecord
  belongs_to :submission
  belongs_to :user

  validates :body, presence: true

  scope :recent, -> { order(created_at: :desc) }
end
