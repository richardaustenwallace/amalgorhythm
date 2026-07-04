class Message < ApplicationRecord
  belongs_to :user
  belongs_to :messageable, polymorphic: true

  validates :body, presence: true

  scope :recent, -> { order(created_at: :asc) }
  scope :latest, ->(n = 50) { order(created_at: :desc).limit(n).reverse }

  def sender_name
    user.display_name.presence || user.email.split("@").first
  end
end
