import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["sidebar", "toggleIcon"]
  static values = { open: { type: Boolean, default: false } }

  connect() {
    // Check localStorage for saved state
    const saved = localStorage.getItem("chatSidebarOpen")
    if (saved === "true") {
      this.openValue = true
      this.updateSidebar()
    }
  }

  toggle() {
    this.openValue = !this.openValue
    localStorage.setItem("chatSidebarOpen", this.openValue)
    this.updateSidebar()
  }

  close() {
    this.openValue = false
    localStorage.setItem("chatSidebarOpen", this.openValue)
    this.updateSidebar()
  }

  updateSidebar() {
    if (this.openValue) {
      this.sidebarTarget.classList.remove("translate-x-full")
      this.toggleIconTarget.classList.add("rotate-180")
    } else {
      this.sidebarTarget.classList.add("translate-x-full")
      this.toggleIconTarget.classList.remove("rotate-180")
    }
  }

  closeOnEscape(event) {
    if (event.key === "Escape" && this.openValue) {
      this.close()
    }
  }
}
