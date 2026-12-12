import { Controller } from "@hotwired/stimulus"

// The demo on the homepage: tap your free days and see which day wins.
export default class extends Controller {
  static targets = ["day", "total", "result", "idea"]
  static values = { friends: Array, people: Number, days: Array }

  connect() {
    this.update()
  }

  update() {
    const mine = this.dayTargets.map((box) => box.checked)
    const counts = this.friendsValue.map((free, i) => free + (mine[i] ? 1 : 0))
    const most = Math.max(...counts)
    // On a tie, the day that also works for you wins
    let best = counts.findIndex((count, i) => count === most && mine[i])
    if (best < 0) best = counts.indexOf(most)

    this.totalTargets.forEach((cell, i) => {
      cell.textContent = counts[i]
      cell.classList.toggle("best", i === best)
    })
    this.element.querySelectorAll("[data-day]").forEach((cell) => cell.classList.toggle("best", Number(cell.dataset.day) === best))

    const { name, idea } = this.daysValue[best]
    this.resultTarget.textContent = most === this.peopleValue
      ? `${name} works for all ${most} of you.`
      : mine[best] ? `${name} works for ${most} of ${this.peopleValue}.` : `${name} works for ${most} of ${this.peopleValue}. Can you make it?`
    this.ideaTarget.textContent = idea
  }
}
