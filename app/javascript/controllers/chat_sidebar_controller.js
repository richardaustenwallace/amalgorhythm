import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["sidebar", "toggleBtn", "overlay"]
  static values = { open: { type: Boolean, default: false } }

  connect() {
    // Start closed - clear any saved state for now
    localStorage.removeItem("chatSidebarOpen")
    this.openValue = false
    this.updateSidebar()
  }

  toggle() {
    this.openValue = !this.openValue
    this.updateSidebar()
  }

  close() {
    this.openValue = false
    this.updateSidebar()
  }

  updateSidebar() {
    if (this.openValue) {
      // Open sidebar
      this.sidebarTarget.classList.remove("translate-x-full")
      if (this.hasToggleBtnTarget) {
        this.toggleBtnTarget.classList.add("hidden")
      }
      if (this.hasOverlayTarget) {
        this.overlayTarget.classList.remove("hidden")
      }
    } else {
      // Close sidebar
      this.sidebarTarget.classList.add("translate-x-full")
      if (this.hasToggleBtnTarget) {
        this.toggleBtnTarget.classList.remove("hidden")
      }
      if (this.hasOverlayTarget) {
        this.overlayTarget.classList.add("hidden")
      }
    }
  }

  closeOnEscape(event) {
    if (event.key === "Escape" && this.openValue) {
      this.close()
    }
  }
}
