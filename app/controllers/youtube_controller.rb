class YoutubeController < ApplicationController
  before_action :authenticate_user!

  def search
    @query = params[:q]
    @results = []

    if @query.present?
      @results = YoutubeService.new.search(@query)
    end

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end
end
