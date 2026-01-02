import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "overlay"]
  static values = { open: { type: Boolean, default: false } }

  toggle() {
    this.openValue = !this.openValue
    this.updateVisibility()
  }

  close() {
    this.openValue = false
    this.updateVisibility()
  }

  updateVisibility() {
    if (this.openValue) {
      this.panelTarget.classList.remove("-translate-x-full")
      this.overlayTarget.classList.remove("hidden")
    } else {
      this.panelTarget.classList.add("-translate-x-full")
      this.overlayTarget.classList.add("hidden")
    }
  }
}
