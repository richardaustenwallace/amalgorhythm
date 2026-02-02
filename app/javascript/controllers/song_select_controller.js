import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "videoId", "title", "artist", "thumbnail", "duration", "selected", "comment"]

  select(event) {
    const button = event.currentTarget
    const song = JSON.parse(button.dataset.song)

    // Populate hidden fields
    this.videoIdTarget.value = song.youtube_video_id
    this.titleTarget.value = song.song_title
    this.artistTarget.value = song.artist_name
    this.thumbnailTarget.value = song.thumbnail_url
    this.durationTarget.value = song.duration_seconds

    // Show selected song preview
    this.selectedTarget.innerHTML = `
      <div class="flex gap-4 p-4 bg-blue-50 border-2 border-blue-500 rounded-lg">
        <img src="${song.thumbnail_url}" alt="" class="w-32 h-24 object-cover rounded">
        <div class="flex-1">
          <h3 class="font-semibold text-lg">${song.song_title}</h3>
          <p class="text-gray-600">${song.artist_name}</p>
          <p class="text-sm text-gray-500">${song.duration_formatted}</p>
        </div>
        <button type="button" data-action="song-select#clear" class="text-gray-400 hover:text-gray-600">
          <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
          </svg>
        </button>
      </div>
    `

    // Show the form
    this.formTarget.classList.remove("hidden")

    // Scroll to form
    this.formTarget.scrollIntoView({ behavior: "smooth", block: "start" })
  }

  clear() {
    this.videoIdTarget.value = ""
    this.titleTarget.value = ""
    this.artistTarget.value = ""
    this.thumbnailTarget.value = ""
    this.durationTarget.value = ""
    this.selectedTarget.innerHTML = ""
    this.formTarget.classList.add("hidden")
    if (this.hasCommentTarget) {
      this.commentTarget.value = ""
    }
  }
}
