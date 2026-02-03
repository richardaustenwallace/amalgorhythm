import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["sheet", "overlay", "openBtn", "messagesContainer", "handle", "content"]
  static values = {
    open: { type: Boolean, default: false },
    height: { type: Number, default: 70 } // percentage of viewport
  }

  connect() {
    this.boundCloseOnEscape = this.closeOnEscape.bind(this)
    document.addEventListener("keydown", this.boundCloseOnEscape)

    // Set initial closed state
    this.sheetTarget.style.transform = "translateY(100%)"
    this.sheetTarget.style.transition = "transform 0.3s ease-out"

    // Track drag state
    this.isDragging = false
    this.startY = 0
    this.startHeight = this.heightValue
  }

  disconnect() {
    document.removeEventListener("keydown", this.boundCloseOnEscape)
  }

  open() {
    this.openValue = true
    this.sheetTarget.classList.remove("hidden")
    this.overlayTarget.classList.remove("hidden")
    this.openBtnTarget.classList.add("hidden")
    document.body.style.overflow = "hidden"

    // Trigger slide up animation
    requestAnimationFrame(() => {
      this.sheetTarget.style.transform = "translateY(0)"
    })

    // Scroll to bottom of messages
    setTimeout(() => {
      if (this.hasMessagesContainerTarget) {
        this.messagesContainerTarget.scrollTop = this.messagesContainerTarget.scrollHeight
      }
    }, 300)
  }

  close() {
    this.openValue = false
    this.sheetTarget.style.transform = "translateY(100%)"
    this.openBtnTarget.classList.remove("hidden")
    document.body.style.overflow = ""

    // Hide after animation completes
    setTimeout(() => {
      if (!this.openValue) {
        this.sheetTarget.classList.add("hidden")
        this.overlayTarget.classList.add("hidden")
      }
    }, 300)
  }

  closeOnEscape(event) {
    if (event.key === "Escape" && this.openValue) {
      this.close()
    }
  }

  // Drag to resize functionality
  startDrag(event) {
    this.isDragging = true
    this.startY = event.type.includes("touch") ? event.touches[0].clientY : event.clientY
    this.startHeight = this.heightValue
    this.sheetTarget.style.transition = "none"

    document.addEventListener("mousemove", this.boundDrag = this.drag.bind(this))
    document.addEventListener("mouseup", this.boundEndDrag = this.endDrag.bind(this))
    document.addEventListener("touchmove", this.boundDrag)
    document.addEventListener("touchend", this.boundEndDrag)
  }

  drag(event) {
    if (!this.isDragging) return

    const currentY = event.type.includes("touch") ? event.touches[0].clientY : event.clientY
    const deltaY = this.startY - currentY
    const deltaPercent = (deltaY / window.innerHeight) * 100
    const newHeight = Math.min(90, Math.max(30, this.startHeight + deltaPercent))

    this.heightValue = newHeight
    this.contentTarget.style.height = `${newHeight}vh`
  }

  endDrag(event) {
    if (!this.isDragging) return

    this.isDragging = false
    this.sheetTarget.style.transition = "transform 0.3s ease-out"

    document.removeEventListener("mousemove", this.boundDrag)
    document.removeEventListener("mouseup", this.boundEndDrag)
    document.removeEventListener("touchmove", this.boundDrag)
    document.removeEventListener("touchend", this.boundEndDrag)

    // If dragged down below 20% threshold, close the sheet
    if (this.heightValue < 35) {
      this.close()
      this.heightValue = 70
      this.contentTarget.style.height = "70vh"
    }
  }
}
