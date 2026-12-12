import { Controller } from "@hotwired/stimulus"

// Shows a save bar as soon as something in the form changes, so nobody leaves without saving.
// Usage:
//   <form data-controller="unsaved" data-action="input->unsaved#changed">
//     <div data-unsaved-target="bar" hidden>… <button type="submit">Save</button></div>
//   </form>
export default class extends Controller {
  static targets = ["bar"]

  changed() {
    this.barTarget.hidden = false
  }
}
