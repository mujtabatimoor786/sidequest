import { Controller } from "@hotwired/stimulus"

// Shows or hides the password in a field, keeping the toggle's state announced.
// Usage:
//   <div data-controller="password-visibility">
//     <input type="password" data-password-visibility-target="input">
//     <button type="button" aria-pressed="false" data-password-visibility-target="toggle"
//             data-action="password-visibility#toggle">…</button>
//   </div>
export default class extends Controller {
  static targets = ["input", "toggle"]

  toggle() {
    const showing = this.inputTarget.type === "text"
    this.inputTarget.type = showing ? "password" : "text"
    this.toggleTarget.setAttribute("aria-pressed", String(!showing))
    this.toggleTarget.setAttribute("aria-label", showing ? "Show password" : "Hide password")
    this.inputTarget.focus()
  }
}
