import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["remaining", "progressBar", "points", "submitButton", "confirmation", "votingControls"]
  static values = { roundId: Number, totalPoints: Number, initialRemaining: Number, submitted: Boolean }

  connect() {
    this.votes = {}
    this.remaining = this.initialRemainingValue
    this.submitted = this.submittedValue || false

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
    if (this.submitted) return
    const submissionId = event.currentTarget.dataset.submissionId
    if (this.remaining <= 0) return

    const currentPoints = this.votes[submissionId] || 0
    this.votes[submissionId] = currentPoints + 1
    this.remaining -= 1

    this.updateDisplay()
    this.saveVote(submissionId, this.votes[submissionId])
  }

  decrement(event) {
    if (this.submitted) return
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

    // Update submit button state
    if (this.hasSubmitButtonTarget) {
      const allPointsUsed = this.remaining === 0
      this.submitButtonTarget.disabled = !allPointsUsed || this.submitted

      if (this.submitted) {
        this.submitButtonTarget.textContent = "Votes Submitted!"
        this.submitButtonTarget.classList.remove("btn-primary")
        this.submitButtonTarget.classList.add("btn-success")
      } else if (allPointsUsed) {
        this.submitButtonTarget.textContent = "Submit Votes"
      } else {
        this.submitButtonTarget.textContent = `Distribute all points to submit (${this.remaining} remaining)`
      }
    }
  }

  async submitVotes() {
    if (this.remaining !== 0 || this.submitted) return

    const url = `/rounds/${this.roundIdValue}/votes/submit`

    try {
      const response = await fetch(url, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": document.querySelector("[name='csrf-token']").content
        }
      })

      const data = await response.json()
      if (response.ok) {
        this.submitted = true
        this.updateDisplay()

        // Show confirmation
        if (this.hasConfirmationTarget) {
          this.confirmationTarget.classList.remove("hidden")
        }
      } else {
        console.error("Submit failed:", data.error)
        alert(data.error || "Failed to submit votes")
      }
    } catch (error) {
      console.error("Submit error:", error)
      alert("Failed to submit votes. Please try again.")
    }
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
