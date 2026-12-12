import { Controller } from "@hotwired/stimulus"

// Opens a <dialog>. Escape, the close button and a click outside close it.
export default class extends Controller {
  static targets = ["dialog"]

  disconnect() {
    this.close()
  }

  open() {
    this.dialogTarget.showModal()
  }

  close() {
    if (this.hasDialogTarget && this.dialogTarget.open) this.dialogTarget.close()
  }

  backdrop(event) {
    if (event.target !== this.dialogTarget) return
    const box = this.dialogTarget.getBoundingClientRect()
    const inside = event.clientX >= box.left && event.clientX <= box.right && event.clientY >= box.top && event.clientY <= box.bottom
    if (!inside) this.close()
  }
}
