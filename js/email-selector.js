const PART_LABELS = {
  cta: "Call-to-action button",
  greeting: "Greeting",
  recipient: "Recipient",
  senderAddress: "Sender address",
  senderName: "Sender name",
  senderNumber: "Sender number",
  signatureCompany: "Signature company",
  signatureName: "Signature name",
  subject: "Subject",
  timestamp: "Timestamp",
  title: "Page title",
  url: "Web address (URL)",
};

function defaultLabel(id) {
  if (PART_LABELS[id]) {
    return PART_LABELS[id];
  }

  const paragraph = id.match(/^paragraph-(\d+)$/);

  if (paragraph) {
    return `Paragraph ${paragraph[1]}`;
  }

  const attachment = id.match(/^attachment-(\d+)$/);

  if (attachment) {
    return `Attachment ${attachment[1]}`;
  }

  const sentence = id.match(/^m(\d+)-s(\d+)$/);

  if (sentence) {
    return `Message ${sentence[1]}, sentence ${sentence[2]}`;
  }

  const blockSentence = id.match(/^block-(\d+)-s(\d+)$/);

  if (blockSentence) {
    return `Block ${blockSentence[1]}, sentence ${blockSentence[2]}`;
  }

  const blockButton = id.match(/^block-(\d+)-button$/);

  if (blockButton) {
    return `Block ${blockButton[1]} button`;
  }

  const block = id.match(/^block-(\d+)$/);

  if (block) {
    return `Block ${block[1]}`;
  }

  return id;
}

function createElement(tagName, className, text) {
  const element = document.createElement(tagName);

  if (className) {
    element.className = className;
  }

  if (text !== undefined) {
    element.textContent = text;
  }

  return element;
}

/**
 * Makes the parts of an email marked with `data-email-part` selectable.
 *
 * @param {object} options
 * @param {() => boolean} [options.canConfirm] Extra condition for enabling confirmation.
 * @param {HTMLElement} [options.confirmButton] Button that confirms the selection.
 * @param {HTMLElement} [options.controls] Element where the count and clear button are rendered.
 * @param {object} [options.labels] Optional labels keyed by part id.
 * @param {(parts: Array<{id: string, label: string, text: string}>) => void} [options.onChange]
 * @param {(parts: Array<{id: string, label: string, text: string}>) => void} [options.onSubmit]
 * @param {HTMLElement} options.root Element containing the rendered email.
 * @returns {object|null}
 */
export function createEmailPartSelector({
  canConfirm = null,
  confirmButton = null,
  controls = null,
  labels = {},
  onChange = null,
  onSubmit = null,
  root,
} = {}) {
  if (!root) {
    return null;
  }

  const selected = new Set();
  let email = null;
  let countElement = null;
  let clearButton = null;
  let locked = false;

  function getPartElements() {
    return [...root.querySelectorAll("[data-email-part]")];
  }

  function labelFor(id) {
    return labels[id] ?? defaultLabel(id);
  }

  function getSelectedParts() {
    return [...selected].map((id) => {
      const element = root.querySelector(`[data-email-part="${id}"]`);

      return {
        id,
        label: labelFor(id),
        text: element?.textContent.trim() ?? "",
      };
    });
  }

  function update() {
    getPartElements().forEach((element) => {
      const isSelected = selected.has(element.dataset.emailPart);

      element.classList.toggle("email-part-selected", isSelected);
      element.setAttribute("aria-pressed", String(isSelected));
      element.classList.toggle("email-part-locked", locked);
      element.setAttribute("aria-disabled", String(locked));
      element.tabIndex = locked ? -1 : 0;
    });

    const parts = getSelectedParts();

    if (countElement) {
      countElement.textContent = `${selected.size} selected`;
      countElement.title = parts.map((part) => part.label).join(", ");
    }

    if (clearButton) {
      clearButton.disabled = locked || selected.size === 0;
    }

    if (confirmButton) {
      confirmButton.disabled =
        locked ||
        (typeof canConfirm === "function" ? !canConfirm() : selected.size === 0);
    }
  }

  function togglePart(element) {
    if (locked) {
      return;
    }

    const id = element.dataset.emailPart;

    if (selected.has(id)) {
      selected.delete(id);
    } else {
      selected.add(id);
    }

    update();
    onChange?.(getSelectedParts());
  }

  function handleClick(event) {
    if (locked) {
      return;
    }

    const element = event.target.closest("[data-email-part]");

    if (!element || !root.contains(element)) {
      return;
    }

    togglePart(element);
  }

  function handleKeydown(event) {
    if (locked) {
      return;
    }

    if (event.key !== "Enter" && event.key !== " ") {
      return;
    }

    const element = event.target.closest("[data-email-part]");

    if (!element || !root.contains(element)) {
      return;
    }

    // Native controls already activate on Enter/Space.
    if (element.matches("button, a, input, select, textarea")) {
      return;
    }

    event.preventDefault();
    togglePart(element);
  }

  function confirm() {
    if (locked) {
      return;
    }

    const parts = getSelectedParts();
    const allowed =
      typeof canConfirm === "function" ? canConfirm() : parts.length > 0;

    if (!allowed) {
      return;
    }

    root.dispatchEvent(
      new CustomEvent("email-parts-confirmed", {
        bubbles: true,
        detail: { email, parts },
      }),
    );

    if (typeof onSubmit === "function") {
      onSubmit(parts);
    }
  }

  function setEmail(nextEmail) {
    email = nextEmail ?? null;
    selected.clear();
    locked = false;

    getPartElements().forEach((element) => {
      element.classList.add("email-part");
      element.setAttribute("role", "button");
      element.setAttribute("tabindex", "0");
    });

    update();
  }

  function clear() {
    if (locked) {
      return;
    }

    selected.clear();
    update();
    onChange?.([]);
  }

  function setSelectedIds(ids) {
    selected.clear();

    const allowed = new Set(Array.isArray(ids) ? ids : []);

    getPartElements().forEach((element) => {
      const id = element.dataset.emailPart;

      if (allowed.has(id)) {
        selected.add(id);
      }
    });

    update();
  }

  function setLocked(value) {
    locked = Boolean(value);
    update();
  }

  function destroy() {
    root.removeEventListener("click", handleClick);
    root.removeEventListener("keydown", handleKeydown);
    confirmButton?.removeEventListener("click", confirm);
    controls?.replaceChildren();
  }

  if (controls) {
    controls.replaceChildren();

    countElement = createElement(
      "span",
      "text-muted text-xs whitespace-nowrap",
    );
    countElement.setAttribute("aria-live", "polite");

    clearButton = createElement(
      "button",
      "text-muted hover:text-danger rounded-control flex size-8 items-center justify-center text-lg leading-none transition-colors disabled:cursor-not-allowed disabled:opacity-40",
      "×",
    );
    clearButton.type = "button";
    clearButton.disabled = true;
    clearButton.title = "Clear all selected suspicious parts";
    clearButton.setAttribute(
      "aria-label",
      "Clear all selected suspicious parts",
    );
    clearButton.addEventListener("click", clear);

    controls.append(countElement, clearButton);
  }

  confirmButton?.addEventListener("click", confirm);
  root.addEventListener("click", handleClick);
  root.addEventListener("keydown", handleKeydown);

  update();

  return {
    clear,
    confirm,
    destroy,
    getSelectedParts,
    setEmail,
    setLocked,
    setSelectedIds,
    update,
  };
}
