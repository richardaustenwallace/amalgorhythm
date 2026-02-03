require "net/http"
require "json"
require "cgi"

class YoutubeService
  BASE_URL = "https://www.googleapis.com/youtube/v3"
  MUSIC_CATEGORY_ID = "10"

  def initialize(api_key = ENV["YOUTUBE_API_KEY"])
    @api_key = api_key
  end

  def search(query, max_results: 10)
    return [] if query.blank?

    response = fetch("/search", {
      part: "snippet",
      q: query,
      type: "video",
      videoCategoryId: MUSIC_CATEGORY_ID,
      maxResults: max_results
    })

    return [] unless response[:success]

    video_ids = response[:data]["items"].map { |item| item["id"]["videoId"] }
    return [] if video_ids.empty?

    # Fetch video details to get duration
    details = fetch_video_details(video_ids)

    response[:data]["items"].map do |item|
      video_id = item["id"]["videoId"]
      detail = details[video_id] || {}

      {
        youtube_video_id: video_id,
        song_title: decode_html(item["snippet"]["title"]),
        artist_name: decode_html(item["snippet"]["channelTitle"]),
        thumbnail_url: item["snippet"]["thumbnails"]["medium"]["url"],
        duration_seconds: detail[:duration_seconds],
        duration_formatted: detail[:duration_formatted]
      }
    end
  end

  def video_details(video_id)
    response = fetch("/videos", {
      part: "snippet,contentDetails",
      id: video_id
    })

    return nil unless response[:success] && response[:data]["items"].any?

    item = response[:data]["items"].first
    duration = parse_duration(item["contentDetails"]["duration"])

    {
      youtube_video_id: video_id,
      song_title: decode_html(item["snippet"]["title"]),
      artist_name: decode_html(item["snippet"]["channelTitle"]),
      thumbnail_url: item["snippet"]["thumbnails"]["medium"]["url"],
      duration_seconds: duration[:seconds],
      duration_formatted: duration[:formatted]
    }
  end

  private

  def fetch(endpoint, params)
    uri = URI("#{BASE_URL}#{endpoint}")
    uri.query = URI.encode_www_form(params.merge(key: @api_key))

    response = Net::HTTP.get_response(uri)
    data = JSON.parse(response.body)

    if response.is_a?(Net::HTTPSuccess)
      { success: true, data: data }
    else
      Rails.logger.error("YouTube API error: #{data}")
      { success: false, error: data["error"]["message"] }
    end
  rescue StandardError => e
    Rails.logger.error("YouTube API request failed: #{e.message}")
    { success: false, error: e.message }
  end

  def fetch_video_details(video_ids)
    response = fetch("/videos", {
      part: "contentDetails",
      id: video_ids.join(",")
    })

    return {} unless response[:success]

    response[:data]["items"].each_with_object({}) do |item, hash|
      duration = parse_duration(item["contentDetails"]["duration"])
      hash[item["id"]] = {
        duration_seconds: duration[:seconds],
        duration_formatted: duration[:formatted]
      }
    end
  end

  def decode_html(text)
    CGI.unescapeHTML(text.to_s)
  end

  def parse_duration(iso_duration)
    # Parse ISO 8601 duration (e.g., "PT4M13S" -> 253 seconds)
    match = iso_duration.match(/PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?/)
    return { seconds: 0, formatted: "0:00" } unless match

    hours = match[1].to_i
    minutes = match[2].to_i
    seconds = match[3].to_i

    total_seconds = (hours * 3600) + (minutes * 60) + seconds

    formatted = if hours > 0
      format("%d:%02d:%02d", hours, minutes, seconds)
    else
      format("%d:%02d", minutes, seconds)
    end

    { seconds: total_seconds, formatted: formatted }
  end
end
