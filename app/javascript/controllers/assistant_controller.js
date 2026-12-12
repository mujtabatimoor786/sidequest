import { Controller } from "@hotwired/stimulus"

// Shows your question and a typing bubble while the planning assistant answers
export default class extends Controller {
  static targets = ["messages", "typing"]

  ask(event) {
    const question = new FormData(event.target).get("content")
    if (!question) return

    const mine = document.createElement("div")
    mine.className = "msg mine"
    mine.innerHTML = '<div class="bubble"><span class="bubble-text"></span></div>'
    mine.querySelector(".bubble-text").textContent = question
    this.pending = [mine, this.typingTarget.content.firstElementChild.cloneNode(true)]
    this.messagesTarget.append(...this.pending)
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
    this.busy(true)
  }

  // The page reloads with the answer. If that failed, take the bubbles away again.
  answered(event) {
    this.busy(false)
    if (!event.detail.success) this.pending?.forEach((bubble) => bubble.remove())
  }

  busy(state) {
    this.element.querySelectorAll("button").forEach((button) => { button.disabled = state })
  }
}
