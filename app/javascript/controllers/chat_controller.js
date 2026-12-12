import { Controller } from "@hotwired/stimulus"

// Messages that arrive live don't know who is looking: put yours on the right, show the time
// where you are, and keep the newest in view
export default class extends Controller {
  static targets = ["message"]
  static values = { me: String }

  messageTargetConnected(message) {
    if (message.dataset.author === this.meValue) message.classList.add("mine")
    const time = message.querySelector("time")
    time.textContent = new Date(time.dateTime).toLocaleString("en-GB", { weekday: "short", hour: "2-digit", minute: "2-digit" }).replace(",", "")
    this.element.scrollTop = this.element.scrollHeight
  }
}
