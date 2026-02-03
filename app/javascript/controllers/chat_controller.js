import { Controller } from "@hotwired/stimulus"
import consumer from "../channels/consumer"

export default class extends Controller {
  static targets = ["messages", "input", "empty"]
  static values = { roomType: String, roomId: Number }

  connect() {
    this.subscription = consumer.subscriptions.create(
      { channel: "ChatChannel", room_type: this.roomTypeValue, room_id: this.roomIdValue },
      {
        received: (data) => this.handleReceived(data)
      }
    )
    this.scrollToBottom()
  }

  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
  }

  send(event) {
    event.preventDefault()

    const body = this.inputTarget.value.trim()
    if (!body) return

    const url = this.roomTypeValue === "league"
      ? `/leagues/${this.roomIdValue}/messages`
      : `/rounds/${this.roomIdValue}/messages`

    fetch(url, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": document.querySelector("[name='csrf-token']").content
      },
      body: JSON.stringify({ message: { body } })
    }).then(response => {
      if (response.ok) {
        this.inputTarget.value = ""
      }
    })
  }

  handleReceived(html) {
    if (this.hasEmptyTarget) {
      this.emptyTarget.remove()
    }
    this.messagesTarget.insertAdjacentHTML("beforeend", html)
    this.scrollToBottom()
  }

  scrollToBottom() {
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
  }
}
