import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu", "iconOpen", "iconClose"]

  toggle() {
    const isHidden = this.menuTarget.classList.contains("hidden")
    this.menuTarget.classList.toggle("hidden", !isHidden)
    this.iconOpenTarget.classList.toggle("hidden", !isHidden)
    this.iconCloseTarget.classList.toggle("hidden", isHidden)
  }
}
