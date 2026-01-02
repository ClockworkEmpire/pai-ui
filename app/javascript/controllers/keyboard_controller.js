import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["item"]
  static values = { selectedIndex: { type: Number, default: -1 } }

  connect() {
    // Listen for keyboard events on the document
    document.addEventListener("keydown", this.handleKeydown.bind(this))
  }

  disconnect() {
    document.removeEventListener("keydown", this.handleKeydown.bind(this))
  }

  handleKeydown(event) {
    // Skip if user is typing in an input
    if (event.target.matches("input, textarea, select")) return

    switch(event.key) {
      case "j": // Move down
        event.preventDefault()
        this.moveDown()
        break
      case "k": // Move up
        event.preventDefault()
        this.moveUp()
        break
      case "Enter": // Open selected
        event.preventDefault()
        this.openSelected()
        break
      case "Escape": // Clear selection
        this.clearSelection()
        break
    }
  }

  moveDown() {
    if (this.selectedIndexValue < this.itemTargets.length - 1) {
      this.selectedIndexValue++
      this.updateSelection()
    }
  }

  moveUp() {
    if (this.selectedIndexValue > 0) {
      this.selectedIndexValue--
      this.updateSelection()
    }
  }

  updateSelection() {
    this.itemTargets.forEach((item, index) => {
      if (index === this.selectedIndexValue) {
        item.classList.add("ring-2", "ring-indigo-500")
        item.scrollIntoView({ block: "nearest" })
      } else {
        item.classList.remove("ring-2", "ring-indigo-500")
      }
    })
  }

  openSelected() {
    const selected = this.itemTargets[this.selectedIndexValue]
    if (selected) {
      const link = selected.querySelector("a") || selected.closest("a")
      if (link) link.click()
    }
  }

  clearSelection() {
    this.selectedIndexValue = -1
    this.itemTargets.forEach(item => {
      item.classList.remove("ring-2", "ring-indigo-500")
    })
  }
}
