class MessagesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_messageable
  before_action :require_membership

  def create
    @message = @messageable.messages.build(message_params)
    @message.user = current_user

    if @message.save
      broadcast_message(@message)
      render html: render_message(@message).html_safe
    else
      head :unprocessable_entity
    end
  end

  private

  def set_messageable
    if params[:league_id]
      @messageable = League.find(params[:league_id])
      @room_type = "league"
    elsif params[:round_id]
      @messageable = Round.find(params[:round_id])
      @room_type = "round"
    end
  end

  def require_membership
    league = @messageable.is_a?(League) ? @messageable : @messageable.league
    unless league.members.include?(current_user)
      head :forbidden
    end
  end

  def message_params
    params.require(:message).permit(:body)
  end

  def broadcast_message(message)
    ActionCable.server.broadcast(
      "chat_#{@room_type}_#{@messageable.id}",
      render_message(message)
    )
  end

  def render_message(message)
    # Rendered without any viewer context — the partial is identical for
    # every subscriber, and ownership styling happens client-side. The
    # renderer needs the real host or avatar URLs point at example.org.
    ApplicationController.renderer.new(
      http_host: request.host_with_port,
      https: request.ssl?
    ).render(
      partial: "messages/message",
      locals: { message: message }
    )
  end
end
