import { Controller } from "@hotwired/stimulus"
import consumer from "channels/consumer"

export default class extends Controller {
  static targets = ["messages", "input", "empty", "error"]
  static values = { roomType: String, roomId: Number, currentUserId: Number }

  connect() {
    this.subscription = consumer.subscriptions.create(
      { channel: "ChatChannel", room_type: this.roomTypeValue, room_id: this.roomIdValue },
      {
        received: (data) => this.appendMessage(data)
      }
    )
    this.styleAllMessages()
    this.scrollToBottom()
  }

  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
  }

  async send(event) {
    event.preventDefault()

    const body = this.inputTarget.value.trim()
    if (!body) return

    const url = this.roomTypeValue === "league"
      ? `/leagues/${this.roomIdValue}/messages`
      : `/rounds/${this.roomIdValue}/messages`

    this.clearError()

    try {
      const response = await fetch(url, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": document.querySelector("[name='csrf-token']").content
        },
        body: JSON.stringify({ message: { body } })
      })

      if (response.ok) {
        this.inputTarget.value = ""
        // Append directly from the response so the message shows up even if
        // the cable connection has dropped; deduped against the broadcast.
        this.appendMessage(await response.text())
      } else {
        this.showError("Couldn't send your message. Please try again.")
      }
    } catch {
      this.showError("Connection problem — your message wasn't sent.")
    }
  }

  appendMessage(html) {
    const template = document.createElement("template")
    template.innerHTML = html.trim()
    const el = template.content.firstElementChild
    if (!el) return

    const id = el.dataset.messageId
    if (id && this.messagesTarget.querySelector(`[data-message-id="${id}"]`)) return

    if (this.hasEmptyTarget) {
      this.emptyTarget.remove()
    }
    this.styleMessage(el)
    this.messagesTarget.appendChild(el)
    this.scrollToBottom()
  }

  styleAllMessages() {
    this.messagesTarget.querySelectorAll(".chat-message").forEach(el => this.styleMessage(el))
  }

  styleMessage(el) {
    if (Number(el.dataset.userId) !== this.currentUserIdValue) return

    el.classList.add("flex-row-reverse")
    el.querySelector(".chat-message-content")?.classList.add("text-right")
    el.querySelector(".chat-message-meta")?.classList.add("flex-row-reverse")

    const bubble = el.querySelector(".chat-message-bubble")
    if (bubble) {
      bubble.classList.remove("bg-gray-100", "text-gray-800")
      bubble.classList.add("bg-indigo-500", "text-white")
    }
  }

  showError(text) {
    if (!this.hasErrorTarget) return
    this.errorTarget.textContent = text
    this.errorTarget.classList.remove("hidden")
  }

  clearError() {
    if (this.hasErrorTarget) {
      this.errorTarget.classList.add("hidden")
    }
  }

  scrollToBottom() {
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
  }
}
