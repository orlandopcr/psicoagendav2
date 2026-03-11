import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  toggleSpecialty(event) {
    const field = document.getElementById("specialty-field")
    if (event.target.value === "professional") {
      field.classList.remove("hidden")
    } else {
      field.classList.add("hidden")
    }
  }
}
