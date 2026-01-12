import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container", "template", "field"]

  addTraveller(event) {
    event.preventDefault()

    const content = this.templateTarget.innerHTML

    // Replace NEW_RECORD with a unique timestamp
    const uniqueId = new Date().getTime()
    const newContent = content.replace(/NEW_RECORD/g, uniqueId)

    // Add the new field to the container
    this.containerTarget.insertAdjacentHTML('beforeend', newContent)
  }

  removeTraveller(event) {
    event.preventDefault()

    const field = event.target.closest('.traveller-field')

    const destroyField = field.querySelector('.destroy-field')
    if (destroyField && destroyField.value === 'false') {
      destroyField.value = '1'
      field.style.display = 'none'
    } else {
      field.remove()
    }

    const visibleFields = this.fieldTargets.filter(f => f.style.display !== 'none')
    if (visibleFields.length === 0 && this.fieldTargets.length > 0) {
      this.fieldTargets[0].style.display = ''
      const destroyInput = this.fieldTargets[0].querySelector('.destroy-field')
      if (destroyInput) destroyInput.value = 'false'
    }
  }
}
