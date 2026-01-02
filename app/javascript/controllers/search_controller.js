import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="search"
// Provides debounced input, keyboard shortcuts (Cmd/Ctrl+K), and clear functionality
export default class extends Controller {
  static targets = ["input", "clearButton"]

  connect() {
    this.debounceTimeout = null
    this.debounceDelay = 300 // ms

    // Set up global keyboard shortcut
    this.boundHandleGlobalKeydown = this.handleGlobalKeydown.bind(this)
    document.addEventListener("keydown", this.boundHandleGlobalKeydown)

    // Initialize clear button visibility
    this.updateClearButton()
  }

  disconnect() {
    // Clean up event listener
    document.removeEventListener("keydown", this.boundHandleGlobalKeydown)

    // Clear any pending debounce
    if (this.debounceTimeout) {
      clearTimeout(this.debounceTimeout)
    }
  }

  // Handle global keyboard shortcuts (Cmd/Ctrl+K)
  handleGlobalKeydown(event) {
    // Check for Cmd+K (Mac) or Ctrl+K (Windows/Linux)
    if ((event.metaKey || event.ctrlKey) && event.key === "k") {
      event.preventDefault()
      this.focusInput()
    }
  }

  // Handle keydown events on the input
  handleKeydown(event) {
    // Escape key clears and blurs
    if (event.key === "Escape") {
      event.preventDefault()
      if (this.inputTarget.value) {
        this.clear()
      } else {
        this.inputTarget.blur()
      }
    }
  }

  // Focus the search input
  focusInput() {
    this.inputTarget.focus()
    this.inputTarget.select()
  }

  // Debounced input handler
  debounce() {
    // Update clear button visibility immediately
    this.updateClearButton()

    // Clear existing timeout
    if (this.debounceTimeout) {
      clearTimeout(this.debounceTimeout)
    }

    // Set new timeout for form submission
    this.debounceTimeout = setTimeout(() => {
      // Only auto-submit if there's a meaningful query (3+ chars)
      // Or if the input is empty (to clear results)
      const query = this.inputTarget.value.trim()
      if (query.length >= 3 || query.length === 0) {
        // Submit the parent form
        this.element.querySelector("form").requestSubmit()
      }
    }, this.debounceDelay)
  }

  // Clear the search input
  clear() {
    this.inputTarget.value = ""
    this.updateClearButton()
    this.inputTarget.focus()

    // Clear any pending debounce
    if (this.debounceTimeout) {
      clearTimeout(this.debounceTimeout)
    }

    // Navigate to search page without query
    window.location.href = "/search"
  }

  // Update clear button visibility based on input value
  updateClearButton() {
    if (this.hasClearButtonTarget) {
      if (this.inputTarget.value.trim()) {
        this.clearButtonTarget.classList.remove("hidden")
      } else {
        this.clearButtonTarget.classList.add("hidden")
      }
    }
  }
}
