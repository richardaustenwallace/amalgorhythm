import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "overlay", "badge"]
  static values = { open: Boolean }

  connect() {
    this.openValue = false
  }

  toggle() {
    this.openValue = !this.openValue
    this.updatePanel()
  }

  open() {
    this.openValue = true
    this.updatePanel()
    this.clearBadge()
  }

  close() {
    this.openValue = false
    this.updatePanel()
  }

  updatePanel() {
    if (this.openValue) {
      this.panelTarget.classList.remove("translate-x-full")
      this.overlayTarget.classList.remove("hidden")
      document.body.classList.add("overflow-hidden", "sm:overflow-auto")
    } else {
      this.panelTarget.classList.add("translate-x-full")
      this.overlayTarget.classList.add("hidden")
      document.body.classList.remove("overflow-hidden", "sm:overflow-auto")
    }
  }

  clearBadge() {
    if (this.hasBadgeTarget) {
      this.badgeTarget.classList.add("hidden")
    }
  }

  // Called when new message received while panel is closed
  showBadge() {
    if (!this.openValue && this.hasBadgeTarget) {
      this.badgeTarget.classList.remove("hidden")
    }
  }

  closeOnEscape(event) {
    if (event.key === "Escape" && this.openValue) {
      this.close()
    }
  }
}
