import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dayLink", "nav", "panel", "navLeft", "navRight"]
  static values = { day: Number }

  connect() {
    this.handleKeydown = this.handleKeydown.bind(this)
    document.addEventListener("keydown", this.handleKeydown)

    this.element.addEventListener("turbo:frame-load", this.updateActiveDay.bind(this))

    // Center the active day on initial load
    requestAnimationFrame(() => this.centerActiveDay())

    // Update arrow visibility on scroll
    if (this.hasNavTarget) {
      this.navTarget.addEventListener("scroll", this.updateArrows.bind(this))
      requestAnimationFrame(() => this.updateArrows())
    }
  }

  disconnect() {
    document.removeEventListener("keydown", this.handleKeydown)
  }

  scrollLeft() {
    if (!this.hasNavTarget) return
    this.navTarget.scrollBy({ left: -200, behavior: "smooth" })
  }

  scrollRight() {
    if (!this.hasNavTarget) return
    this.navTarget.scrollBy({ left: 200, behavior: "smooth" })
  }

  updateArrows() {
    if (!this.hasNavTarget) return

    const nav = this.navTarget
    const atStart = nav.scrollLeft <= 1
    const atEnd = nav.scrollLeft + nav.clientWidth >= nav.scrollWidth - 1

    if (this.hasNavLeftTarget) {
      this.navLeftTarget.classList.toggle("day-nav__arrow--hidden", atStart)
    }
    if (this.hasNavRightTarget) {
      this.navRightTarget.classList.toggle("day-nav__arrow--hidden", atEnd)
    }
  }

  handleKeydown(event) {
    if (event.target.tagName === "INPUT" || event.target.tagName === "TEXTAREA") return

    const currentDay = this.currentDay()
    if (currentDay === null) return

    let nextDay = null

    if (event.key === "ArrowRight" && currentDay < 29) {
      nextDay = currentDay + 1
    } else if (event.key === "ArrowLeft" && currentDay > 0) {
      nextDay = currentDay - 1
    }

    if (nextDay !== null) {
      event.preventDefault()
      const link = this.dayLinkTargets.find(el => parseInt(el.dataset.day, 10) === nextDay)
      if (link) link.click()
    }
  }

  updateActiveDay() {
    const panel = this.panelTarget
    const currentDay = parseInt(panel.dataset.day, 10)

    this.dayLinkTargets.forEach(link => {
      const linkDay = parseInt(link.dataset.day, 10)
      link.classList.toggle("day-nav__link--active", linkDay === currentDay)
    })

    this.centerActiveDay()
  }

  centerActiveDay() {
    const activeLink = this.dayLinkTargets.find(link =>
      link.classList.contains("day-nav__link--active")
    )
    if (!activeLink || !this.hasNavTarget) return

    const nav = this.navTarget
    const linkCenter = activeLink.offsetLeft + activeLink.offsetWidth / 2
    const navCenter = nav.clientWidth / 2
    const scrollTo = linkCenter - navCenter

    nav.scrollTo({ left: scrollTo, behavior: "smooth" })
  }

  currentDay() {
    const panel = this.element.querySelector("[data-day][id='day-panel']")
    if (!panel) return null
    return parseInt(panel.dataset.day, 10)
  }
}
