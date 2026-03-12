import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["roleSelector", "form", "roleInput", "specialtyField"]

  selectRole(event) {
    const role = event.currentTarget.dataset.role
    this.roleInputTarget.value = role
    this.roleSelectorTarget.classList.add("hidden")
    this.formTarget.classList.remove("hidden")

    if (role === "professional") {
      this.specialtyFieldTarget.classList.remove("hidden")
    } else {
      this.specialtyFieldTarget.classList.add("hidden")
    }
  }

  toggleSpecialty(event) {
    if (event.target.value === "professional") {
      this.specialtyFieldTarget.classList.remove("hidden")
    } else {
      this.specialtyFieldTarget.classList.add("hidden")
    }
  }
}
