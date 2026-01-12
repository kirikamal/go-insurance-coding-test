import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "cruiseCheckbox",
    "snowCheckbox",
    "snowDates",
    "basicPrice",
    "plusPrice",
    "elitePrice",
    "basicCruiseRow",
    "basicCruiseAmount",
    "basicSnowRow",
    "basicSnowAmount",
    "plusCruiseRow",
    "plusCruiseAmount",
    "plusSnowRow",
    "plusSnowAmount",
    "eliteCruiseRow",
    "eliteCruiseAmount",
    "eliteSnowRow",
    "eliteSnowAmount"
  ]

  static values = {
    quoteId: Number
  }

  connect() {
    console.log("Quote calculator connected")
  }

  toggleCruise() {
    this.updatePrices()
  }

  toggleSnow() {
    if (this.snowCheckboxTarget.checked) {
      this.snowDatesTarget.classList.remove('hidden')
    } else {
      this.snowDatesTarget.classList.add('hidden')
    }
    this.updatePrices()
  }

  updatePrices() {
    const params = {
      cruise: this.cruiseCheckboxTarget.checked,
      snow: this.snowCheckboxTarget.checked,
      snow_start_date: this.getSnowStartDate(),
      snow_end_date: this.getSnowEndDate()
    }

    fetch(`/quotes/${this.quoteIdValue}/calculate`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': this.csrfToken()
      },
      body: JSON.stringify(params)
    })
    .then(response => response.json())
    .then(data => {
      if (data.basic) {
        console.log('data.basic', data.basic)
        this.basicPriceTarget.textContent = `$${data.basic.total.toFixed(2)}`
        this.updateAddonRows('basic', data.basic, params.cruise, params.snow)
      }

      if (data.plus) {
        this.plusPriceTarget.textContent = `$${data.plus.total.toFixed(2)}`
        this.updateAddonRows('plus', data.plus, params.cruise, params.snow)
      }

      if (data.elite) {
        this.elitePriceTarget.textContent = `$${data.elite.total.toFixed(2)}`
        this.updateAddonRows('elite', data.elite, params.cruise, params.snow)
      }
    })
    .catch(error => {
      console.error('Error calculating prices:', error)
    })
  }

  updateAddonRows(coverType, pricing, showCruise, showSnow) {
    const cruiseRow = this[`${coverType}CruiseRowTarget`]
    const cruiseAmount = this[`${coverType}CruiseAmountTarget`]
    const snowRow = this[`${coverType}SnowRowTarget`]
    const snowAmount = this[`${coverType}SnowAmountTarget`]

    if (showCruise && pricing.cruise_addon > 0) {
      cruiseRow.style.display = 'flex'
      cruiseAmount.textContent = `$${pricing.cruise_addon.toFixed(2)}`
    } else {
      cruiseRow.style.display = 'none'
    }

    if (showSnow && pricing.snow_addon > 0) {
      snowRow.style.display = 'flex'
      snowAmount.textContent = `$${pricing.snow_addon.toFixed(2)}`
    } else {
      snowRow.style.display = 'none'
    }
  }

  csrfToken() {
    return document.querySelector("[name='csrf-token']").content
  }

  getSnowStartDate() {
    const field = document.getElementById('snow_start_date')
    return field ? field.value : ''
  }

  getSnowEndDate() {
    const field = document.getElementById('snow_end_date')
    return field ? field.value : ''
  }
}
