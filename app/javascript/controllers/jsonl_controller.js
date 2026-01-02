import { Controller } from "@hotwired/stimulus"

// JSONL Viewer controller for handling JSONL file display
// Manages pagination state and entry interactions
export default class extends Controller {
  static values = {
    path: String
  }

  connect() {
    // Controller connected - can be extended for additional functionality
    // such as keyboard navigation, search/filter, or auto-refresh
  }

  disconnect() {
    // Cleanup if needed
  }
}
