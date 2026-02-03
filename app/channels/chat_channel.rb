class ChatChannel < ApplicationCable::Channel
  def subscribed
    @room_type = params[:room_type]
    @room_id = params[:room_id]

    if authorized?
      stream_from "chat_#{@room_type}_#{@room_id}"
    else
      reject
    end
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end

  private

  def authorized?
    case @room_type
    when "league"
      league = League.find_by(id: @room_id)
      league&.members&.include?(current_user)
    when "round"
      round = Round.find_by(id: @room_id)
      round&.league&.members&.include?(current_user)
    else
      false
    end
  end
end
