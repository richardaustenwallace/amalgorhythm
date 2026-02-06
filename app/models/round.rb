class Round < ApplicationRecord
  belongs_to :league
  has_many :submissions, dependent: :destroy
  has_many :voting_completions, dependent: :destroy

  enum :status, { pending: 0, submission: 1, voting: 2, completed: 3 }

  validates :theme, presence: true
  validates :round_number, presence: true, uniqueness: { scope: :league_id }

  after_update :create_playlist_on_voting_start, if: :status_changed_to_voting?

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

  def finalize_results!
    return unless voting? # Only finalize from voting phase

    transaction do
      # Calculate winner(s) - could be ties
      max_points = submissions.maximum(:points_received)
      winners = max_points && max_points > 0 ? submissions.where(points_received: max_points) : []

      # Award points to all participants based on votes received
      submissions.includes(:user).each do |submission|
        membership = league.memberships.find_by(user_id: submission.user_id)
        next unless membership

        # Add points received from votes
        points_to_add = submission.points_received

        # Add bonus for winners
        if winners.include?(submission)
          points_to_add += league.bonus_for_winner
        end

        membership.increment!(:total_points, points_to_add) if points_to_add > 0
      end

      update!(status: :completed)
    end
  end

  def create_youtube_playlist
    return if youtube_playlist_id.present?
    return if submissions.empty?

    result = YoutubePlaylistService.new.create_round_playlist(self)
    update_columns(
      youtube_playlist_id: result[:playlist_id],
      youtube_playlist_url: result[:playlist_url]
    )
  rescue YoutubePlaylistService::PlaylistError => e
    Rails.logger.error("Failed to create YouTube playlist for round #{id}: #{e.message}")
  rescue StandardError => e
    Rails.logger.error("Unexpected error creating YouTube playlist for round #{id}: #{e.message}")
  end

  private

  def status_changed_to_voting?
    saved_change_to_status? && voting?
  end

  def create_playlist_on_voting_start
    create_youtube_playlist
  end
end
