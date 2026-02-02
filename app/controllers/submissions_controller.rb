class SubmissionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_round, only: [ :create ]

  def create
    @submission = current_user.submissions.build(submission_params)

    if @round
      @submission.round = @round

      # Validate round is in submission phase
      unless @round.submission_phase?
        redirect_to root_path, alert: "This round is not accepting submissions"
        return
      end

      # Check if user is a member of the league
      unless @round.league.members.include?(current_user)
        redirect_to root_path, alert: "You must be a member of this league to submit"
        return
      end
    end

    if @submission.save
      if @round
        redirect_to round_path(@round), notice: "Song submitted successfully!"
      else
        redirect_to youtube_search_path, notice: "Song submitted successfully!"
      end
    else
      redirect_to youtube_search_path, alert: @submission.errors.full_messages.join(", ")
    end
  end

  def destroy
    @submission = current_user.submissions.find(params[:id])
    round = @submission.round

    if round&.submission_phase?
      @submission.destroy
      redirect_to round_path(round), notice: "Submission removed"
    else
      redirect_to round_path(round), alert: "Cannot remove submission - submission phase has ended"
    end
  end

  private

  def set_round
    @round = Round.find(params[:submission][:round_id]) if params[:submission][:round_id].present?
  end

  def submission_params
    params.require(:submission).permit(
      :youtube_video_id,
      :song_title,
      :artist_name,
      :thumbnail_url,
      :duration_seconds,
      :submitter_comment
    )
  end
end
