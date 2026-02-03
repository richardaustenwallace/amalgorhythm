import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["remaining", "progressBar", "points"]
  static values = { roundId: Number, totalPoints: Number, initialRemaining: Number }

  connect() {
    this.votes = {}
    this.remaining = this.initialRemainingValue

    // Initialize from existing votes shown in the DOM
    this.pointsTargets.forEach(el => {
      const submissionId = el.dataset.submissionId
      const points = parseInt(el.textContent.trim()) || 0
      if (points > 0) {
        this.votes[submissionId] = points
      }
    })

    this.updateDisplay()
  }

  increment(event) {
    const submissionId = event.currentTarget.dataset.submissionId
    if (this.remaining <= 0) return

    const currentPoints = this.votes[submissionId] || 0
    this.votes[submissionId] = currentPoints + 1
    this.remaining -= 1

    this.updateDisplay()
    this.saveVote(submissionId, this.votes[submissionId])
  }

  decrement(event) {
    const submissionId = event.currentTarget.dataset.submissionId
    const currentPoints = this.votes[submissionId] || 0
    if (currentPoints <= 0) return

    this.votes[submissionId] = currentPoints - 1
    this.remaining += 1

    this.updateDisplay()
    this.saveVote(submissionId, this.votes[submissionId])
  }

  updateDisplay() {
    // Update remaining points counter
    if (this.hasRemainingTarget) {
      this.remainingTarget.textContent = this.remaining
    }

    // Update progress bar
    if (this.hasProgressBarTarget) {
      const used = this.totalPointsValue - this.remaining
      const percentage = (used / this.totalPointsValue) * 100
      this.progressBarTarget.style.width = `${percentage}%`
    }

    // Update individual submission point displays
    this.pointsTargets.forEach(el => {
      const submissionId = el.dataset.submissionId
      el.textContent = this.votes[submissionId] || 0
    })
  }

  async saveVote(submissionId, points) {
    const url = `/rounds/${this.roundIdValue}/votes`

    try {
      const response = await fetch(url, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": document.querySelector("[name='csrf-token']").content
        },
        body: JSON.stringify({ submission_id: submissionId, points: points })
      })

      const data = await response.json()
      if (!response.ok) {
        console.error("Vote save failed:", data.error)
        // Revert on error
        this.remaining = data.points_remaining || this.remaining
        this.updateDisplay()
      }
    } catch (error) {
      console.error("Vote save error:", error)
    }
  }
}
