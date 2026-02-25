import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["professional", "service", "date", "slotsContainer", "servicesContainer", "startAt"]

  async loadServices() {
    const professionalId = this.professionalTarget.value
    if (!professionalId) return

    const response = await fetch(`/appointments/professional_services?professional_id=${professionalId}`)
    const services = await response.json()

    let html = '<select name="appointment[service_id]" class="block w-full rounded-lg border-gray-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm" data-booking-target="service" data-action="change->booking#loadSlots">'
    html += '<option value="">Selecciona un servicio</option>'
    services.forEach(s => {
      html += `<option value="${s.id}">${s.name} (${s.duration} - ${s.price})</option>`
    })
    html += '</select>'
    this.servicesContainerTarget.innerHTML = html
  }

  async loadSlots() {
    const professionalId = this.professionalTarget.value
    const serviceEl = this.element.querySelector('[name="appointment[service_id]"]')
    const serviceId = serviceEl ? serviceEl.value : null
    const date = this.dateTarget.value

    if (!professionalId || !serviceId || !date) return

    this.slotsContainerTarget.innerHTML = '<p class="text-sm text-gray-500 col-span-full">Cargando horarios...</p>'

    const response = await fetch(`/appointments/available_slots?professional_id=${professionalId}&service_id=${serviceId}&date=${date}`)
    const slots = await response.json()

    if (slots.length === 0) {
      this.slotsContainerTarget.innerHTML = '<p class="text-sm text-gray-500 col-span-full">No hay horarios disponibles para esta fecha</p>'
      return
    }

    let html = ''
    slots.forEach(slot => {
      html += `<button type="button" data-action="click->booking#selectSlot" data-start="${slot.start_at}" class="px-4 py-3 border-2 border-indigo-200 rounded-lg text-sm font-medium text-indigo-700 hover:bg-indigo-600 hover:text-white hover:border-indigo-600 transition">${slot.formatted}</button>`
    })
    this.slotsContainerTarget.innerHTML = html
  }

  selectSlot(event) {
    // Remove selection from others
    this.slotsContainerTarget.querySelectorAll('button').forEach(btn => {
      btn.classList.remove('bg-indigo-600', 'text-white', 'border-indigo-600')
      btn.classList.add('border-indigo-200', 'text-indigo-700')
    })

    // Select this one
    event.currentTarget.classList.add('bg-indigo-600', 'text-white', 'border-indigo-600')
    event.currentTarget.classList.remove('border-indigo-200', 'text-indigo-700')

    // Set hidden field
    this.startAtTarget.value = event.currentTarget.dataset.start
  }
}
