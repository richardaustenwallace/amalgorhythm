class Submission < ApplicationRecord
  belongs_to :round
  belongs_to :user
  has_many :votes, dependent: :destroy
  has_many :comments, dependent: :destroy

  validates :youtube_video_id, presence: true
  validates :user_id, uniqueness: { scope: :round_id, message: "has already submitted for this round" }

  def youtube_url
    "https://www.youtube.com/watch?v=#{youtube_video_id}"
  end

  def youtube_embed_url
    "https://www.youtube.com/embed/#{youtube_video_id}"
  end

  def recalculate_points!
    update!(points_received: votes.sum(:points))
  end
end
