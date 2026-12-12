import { Controller } from "@hotwired/stimulus"

const KEY = "sq-theme"

// Switches between the dark and light theme and remembers the choice in this browser.
// shared/_theme_boot applies the saved theme before the first paint.
// Usage: <button data-controller="theme" data-action="theme#toggle">…</button>
export default class extends Controller {
  connect() {
    this.device = matchMedia("(prefers-color-scheme: light)")
    this.followDevice = () => { if (!this.saved) this.apply(this.device.matches ? "light" : "dark") }
    this.followOtherTabs = (event) => { if (event.key === KEY && event.newValue) this.apply(event.newValue) }
    this.device.addEventListener("change", this.followDevice)
    window.addEventListener("storage", this.followOtherTabs)
  }

  disconnect() {
    this.device.removeEventListener("change", this.followDevice)
    window.removeEventListener("storage", this.followOtherTabs)
  }

  toggle() {
    const next = document.documentElement.dataset.bsTheme === "light" ? "dark" : "light"
    try { localStorage.setItem(KEY, next) } catch { /* storage blocked: lasts until the next full load */ }

    const calm = matchMedia("(prefers-reduced-motion: reduce)").matches
    if (!document.startViewTransition || calm) return this.apply(next)
    this.spread(next)
  }

  // Reveals the new theme in a circle that grows from the switch
  spread(next) {
    const root = document.documentElement
    const box = this.element.getBoundingClientRect()
    const x = box.left + Math.min(box.width, 44) / 2
    const y = box.top + box.height / 2
    const radius = Math.hypot(Math.max(x, innerWidth - x), Math.max(y, innerHeight - y))

    root.classList.add("theme-switching")
    const transition = document.startViewTransition(() => this.apply(next))
    transition.ready.then(() => {
      root.animate(
        { clipPath: [`circle(0 at ${x}px ${y}px)`, `circle(${radius}px at ${x}px ${y}px)`] },
        { duration: 450, easing: "cubic-bezier(.4, 0, .2, 1)", pseudoElement: "::view-transition-new(root)" }
      )
    }).catch(() => {}) // skipped, e.g. by a second quick click: the theme is applied anyway
    transition.finished.finally(() => root.classList.remove("theme-switching"))
  }

  apply(theme) {
    document.documentElement.dataset.bsTheme = theme
    const bar = document.querySelector('meta[name="theme-color"]')
    if (bar) bar.content = theme === "light" ? "#EAF0F7" : "#0B1220"
  }

  get saved() {
    try { return localStorage.getItem(KEY) } catch { return null }
  }
}
