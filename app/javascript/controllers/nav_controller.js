import { Controller } from "@hotwired/stimulus"

// On phones the menu is one row that scrolls sideways: start with the current page in view.
export default class extends Controller {
  connect() {
    const active = this.element.querySelector(".active")
    if (active) this.element.scrollLeft = active.offsetLeft - this.element.offsetLeft - 16
  }
}
