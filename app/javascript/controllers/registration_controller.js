import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["roleSelector", "form", "roleInput", "googleRoleInput", "specialtyField"]

  selectRole(event) {
    const role = event.currentTarget.dataset.role
    this.roleInputTarget.value = role
    if (this.hasGoogleRoleInputTarget) {
      this.googleRoleInputTarget.value = role
    }
    // Persist role in cookie so it survives the Google OAuth redirect
    const secure = location.protocol === "https:" ? "; Secure" : ""
    document.cookie = `pending_google_role=${role}; path=/; max-age=300; SameSite=Lax${secure}`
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
