import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["sidebar", "overlay"]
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
      this.sidebarTarget.classList.remove("-translate-x-full")
      this.overlayTarget.classList.remove("hidden")
    } else {
      this.sidebarTarget.classList.add("-translate-x-full")
      this.overlayTarget.classList.add("hidden")
    }
  }
}
