import { Controller } from "@hotwired/stimulus"

const COLORS = ["--sq-lime", "--sq-teal", "--sq-orange", "--sq-blue", "--sq-gold"]

// One burst when a vote turns into a plan
export default class extends Controller {
  connect() {
    if (matchMedia("(prefers-reduced-motion: reduce)").matches) return

    this.element.className = "confetti"
    for (let i = 0; i < 70; i++) {
      const piece = document.createElement("i")
      piece.style.background = `var(${COLORS[i % COLORS.length]})`
      this.element.append(piece)
      const x = (Math.random() - 0.5) * innerWidth * 0.9
      const up = -(0.25 + Math.random() * 0.4) * innerHeight
      const spin = (Math.random() - 0.5) * 900
      piece.animate([
        { transform: "translate(0, 0)", opacity: 1 },
        { transform: `translate(${x * 0.7}px, ${up}px) rotate(${spin / 2}deg)`, opacity: 1, offset: 0.4, easing: "ease-in" },
        { transform: `translate(${x}px, ${innerHeight * 0.5}px) rotate(${spin}deg)`, opacity: 0 }
      ], { duration: 1800 + Math.random() * 900, easing: "cubic-bezier(.1, .7, .3, 1)", fill: "forwards" })
    }
    this.timeout = setTimeout(() => this.element.remove(), 3000)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
