import { Controller } from "@hotwired/stimulus"

// Shows placeholder cards while the assistant looks for ideas
export default class extends Controller {
  static targets = ["waiting"]

  wait() {
    this.waitingTarget.hidden = false
  }

  done() {
    this.waitingTarget.hidden = true
  }
}
