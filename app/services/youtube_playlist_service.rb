require "net/http"
require "json"

class YoutubePlaylistService
  BASE_URL = "https://www.googleapis.com/youtube/v3"
  OAUTH_URL = "https://oauth2.googleapis.com/token"

  class PlaylistError < StandardError; end

  def initialize
    @client_id = ENV["YOUTUBE_CLIENT_ID"]
    @client_secret = ENV["YOUTUBE_CLIENT_SECRET"]
    @refresh_token = ENV["YOUTUBE_REFRESH_TOKEN"]
  end

  def create_round_playlist(round)
    access_token = fetch_access_token
    raise PlaylistError, "Failed to obtain access token" unless access_token

    title = "#{round.league.name} - Round #{round.round_number}: #{round.theme}"
    description = "Playlist for #{round.league.name}, Round #{round.round_number}.\n" \
                  "Theme: #{round.theme}\n" \
                  "Created by Amalgorhythm"

    playlist_id = create_playlist(access_token, title: title, description: description)
    raise PlaylistError, "Failed to create playlist" unless playlist_id

    round.submissions.each do |submission|
      add_video_to_playlist(access_token, playlist_id: playlist_id, video_id: submission.youtube_video_id)
    end

    playlist_url = "https://www.youtube.com/playlist?list=#{playlist_id}"

    { playlist_id: playlist_id, playlist_url: playlist_url }
  end

  private

  def fetch_access_token
    uri = URI(OAUTH_URL)
    response = Net::HTTP.post_form(uri, {
      client_id: @client_id,
      client_secret: @client_secret,
      refresh_token: @refresh_token,
      grant_type: "refresh_token"
    })

    if response.is_a?(Net::HTTPSuccess)
      data = JSON.parse(response.body)
      data["access_token"]
    else
      Rails.logger.error("YouTube OAuth error: #{response.body}")
      nil
    end
  rescue StandardError => e
    Rails.logger.error("YouTube OAuth request failed: #{e.message}")
    nil
  end

  def create_playlist(access_token, title:, description:)
    uri = URI("#{BASE_URL}/playlists?part=snippet,status")

    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{access_token}"
    request["Content-Type"] = "application/json"
    request.body = {
      snippet: {
        title: title.truncate(150),
        description: description.truncate(5000)
      },
      status: {
        privacyStatus: "unlisted"
      }
    }.to_json

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    if response.is_a?(Net::HTTPSuccess)
      data = JSON.parse(response.body)
      data["id"]
    else
      Rails.logger.error("YouTube create playlist error: #{response.body}")
      nil
    end
  rescue StandardError => e
    Rails.logger.error("YouTube create playlist request failed: #{e.message}")
    nil
  end

  def add_video_to_playlist(access_token, playlist_id:, video_id:)
    uri = URI("#{BASE_URL}/playlistItems?part=snippet")

    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{access_token}"
    request["Content-Type"] = "application/json"
    request.body = {
      snippet: {
        playlistId: playlist_id,
        resourceId: {
          kind: "youtube#video",
          videoId: video_id
        }
      }
    }.to_json

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    if response.is_a?(Net::HTTPSuccess)
      true
    else
      Rails.logger.error("YouTube add video error for #{video_id}: #{response.body}")
      false
    end
  rescue StandardError => e
    Rails.logger.error("YouTube add video request failed: #{e.message}")
    false
  end
end
