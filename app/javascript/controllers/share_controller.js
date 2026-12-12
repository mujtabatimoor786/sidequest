import { Controller } from "@hotwired/stimulus"

// Opens the phone's own share menu, where there is one (see shared/_share_invite)
export default class extends Controller {
  static targets = ["native"]
  static values = { title: String, text: String, url: String }

  connect() {
    if (this.hasNativeTarget) this.nativeTarget.hidden = !navigator.share
  }

  async open() {
    try {
      await navigator.share({ title: this.titleValue, text: this.textValue, url: this.urlValue })
    } catch { /* closed the menu without sharing */ }
  }

  select(event) {
    event.target.select()
  }
}
