// Entry point for the build script in your package.json
import { Turbo } from "@hotwired/turbo-rails";
import "./controllers";

import "bootstrap/dist/css/bootstrap.min.css";
import "bootstrap";

import "./styles/main.css";

import { library, dom } from "@fortawesome/fontawesome-svg-core";
import {
  faArrowLeft,
  faFloppyDisk,
  faListCheck,
  faMagnifyingGlass,
  faPlus,
  faRotateLeft,
  faTableCellsLarge,
  faXmark,
} from "@fortawesome/free-solid-svg-icons";
import {
  faEye,
  faFileLines,
  faPenToSquare,
  faTrashCan,
  faWindowRestore,
} from "@fortawesome/free-regular-svg-icons";

library.add(
  faArrowLeft,
  faEye,
  faFileLines,
  faFloppyDisk,
  faListCheck,
  faMagnifyingGlass,
  faPenToSquare,
  faPlus,
  faRotateLeft,
  faTableCellsLarge,
  faTrashCan,
  faWindowRestore,
  faXmark,
);
dom.watch();

Turbo.StreamActions.close_modal = function () {
  const targetId = this.getAttribute("target") || "shared-modal";
  const modal = document.getElementById(targetId);
  const modalControllerElement = modal?.closest("[data-controller~='modal']");
  const controller = modalControllerElement
    ? window.Stimulus.getControllerForElementAndIdentifier(modalControllerElement, "modal")
    : null;

  if (controller) {
    controller.close();
  }
};
