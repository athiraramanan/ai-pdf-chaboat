import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  send(event) {
    event.preventDefault()
    event.target.reset()
  }
}
