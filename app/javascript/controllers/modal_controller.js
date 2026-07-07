import { Controller } from "@hotwired/stimulus";
import { Modal } from "bootstrap";

export default class extends Controller {
  static targets = ["dialog", "content"];

  connect() {
    this.modal = Modal.getOrCreateInstance(this.dialogTarget);
    this.dialogTarget.addEventListener("hidden.bs.modal", () => {
      this.contentTarget.innerHTML = "";
    });
  }

  async open(event) {
    event.preventDefault();

    const response = await fetch(event.currentTarget.href, {
      headers: { Accept: "text/html" },
      credentials: "same-origin",
    });

    if (!response.ok) {
      throw new Error(`Modal request failed: ${response.status}`);
    }

    this.contentTarget.innerHTML = await response.text();
    this.modal.show();
  }

  close() {
    this.modal.hide();
  }
}
