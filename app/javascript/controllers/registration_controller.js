import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  toggleProfessionalFields(event) {
    const fields = document.getElementById("professional-fields")
    if (event.target.value === "professional") {
      fields.classList.remove("hidden")
    } else {
      fields.classList.add("hidden")
    }
  }

  toggleOrgFields(event) {
    const orgFields = document.getElementById("org-fields")
    if (event.target.checked) {
      orgFields.classList.add("hidden")
    } else {
      orgFields.classList.remove("hidden")
    }
  }

  toggleNewOrg(event) {
    const newOrgFields = document.getElementById("new-org-fields")
    if (event.target.value === "") {
      newOrgFields.classList.remove("hidden")
    } else {
      newOrgFields.classList.add("hidden")
    }
  }
}
