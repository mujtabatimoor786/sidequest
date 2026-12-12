import { Controller } from "@hotwired/stimulus"

// "Quick start" buttons fill in the new event form. Everything can still be changed.
export default class extends Controller {
  static targets = ["name", "description"]

  fill({ params }) {
    this.nameTarget.value = params.name
    this.descriptionTarget.value = params.description
    this.nameTarget.focus()
    this.nameTarget.select()
  }
}
