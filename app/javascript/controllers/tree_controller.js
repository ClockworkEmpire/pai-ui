import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle", "children", "icon"]
  static values = {
    expanded: { type: Boolean, default: false },
    path: String
  }

  connect() {
    // Restore state from sessionStorage
    const stored = sessionStorage.getItem(`tree_${this.pathValue}`)
    if (stored === "expanded") {
      this.expand()
    }
  }

  toggle() {
    if (this.expandedValue) {
      this.collapse()
    } else {
      this.expand()
    }
  }

  expand() {
    this.expandedValue = true
    this.childrenTarget.classList.remove("hidden")
    this.iconTarget.classList.add("rotate-90")
    sessionStorage.setItem(`tree_${this.pathValue}`, "expanded")
  }

  collapse() {
    this.expandedValue = false
    this.childrenTarget.classList.add("hidden")
    this.iconTarget.classList.remove("rotate-90")
    sessionStorage.setItem(`tree_${this.pathValue}`, "collapsed")
  }
}
