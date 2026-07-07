import { Controller } from "@hotwired/stimulus";
import { Modal } from "bootstrap";

export default class extends Controller {
  static targets = ["dialog", "content"];

  connect() {
    this.modal = Modal.getOrCreateInstance(this.dialogTarget);
    this.handleHidden = () => {
      this.contentTarget.innerHTML = "";
    };
    this.handleDocumentClick = this.handleDocumentClick.bind(this);

    this.dialogTarget.addEventListener("hidden.bs.modal", this.handleHidden);
    document.addEventListener("click", this.handleDocumentClick);
  }

  disconnect() {
    this.dialogTarget.removeEventListener("hidden.bs.modal", this.handleHidden);
    document.removeEventListener("click", this.handleDocumentClick);
  }

  handleDocumentClick(event) {
    const trigger = event.target.closest("a[data-modal-trigger]");

    if (!trigger) return;
    if (event.defaultPrevented || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;

    event.preventDefault();
    this.open(trigger);
  }

  async open(trigger) {
    const response = await fetch(trigger.href, {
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
