import { Controller } from "@hotwired/stimulus"

// Fades out a flash message after `delay` ms, then removes it from the page.
// Usage: <div data-controller="flash" data-flash-delay-value="3000">…</div>
export default class extends Controller {
  static values = { delay: { type: Number, default: 3000 } }

  connect() {
    this.timeout = setTimeout(() => this.dismiss(), this.delayValue)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }

  dismiss() {
    this.element.classList.remove("show") // Bootstrap's .fade transitions opacity to 0
    setTimeout(() => this.element.remove(), 200)
  }
}
