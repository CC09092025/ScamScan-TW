import { loadScenarioData } from "./data-loader.js";
import { createEmailReview } from "./email-review.js";
import {
  clearScenarioResult,
  loadSavedScenarioResults,
  saveScenarioResult,
} from "./scenario-results.js";

const INBOX_LIST_ID = "inbox-list";

const BASE_ITEM_CLASSES = "flex items-center gap-3 px-4 py-3 sm:px-5 sm:py-4";
const SELECTED_ITEM_CLASSES = `${BASE_ITEM_CLASSES} bg-surface-muted`;
const UNSELECTED_ITEM_CLASSES = `${BASE_ITEM_CLASSES} hover:bg-bg transition-colors`;

const STATUS_UNCOMPLETED_CLASSES = "bg-status-unplayed";
const STATUS_RESULT_CLASSES = {
  complete: "bg-status-passed",
  incorrect: "bg-status-failed",
  missed: "bg-status-missed",
};
const STATUS_RESULT_TITLES = {
  complete: "Completed successfully",
  incorrect: "Incorrect selections",
  missed: "Suspicious items missed",
};

// Populate a single element with plain text (never interpreted as HTML).
function setText(id, value) {
  const element = document.getElementById(id);

  if (element) {
    element.textContent = value ?? "";
  }
}

// Mark an element as a selectable part of the email.
function markEmailPart(id, part) {
  const element = document.getElementById(id);

  if (element) {
    element.dataset.emailPart = part;
  }
}

function createElement(tagName, className, text) {
  const element = document.createElement(tagName);

  if (className) {
    element.className = className;
  }

  if (text !== undefined) {
    element.textContent = text ?? "";
  }

  return element;
}

function createLoadingIndicator() {
  const wrapper = createElement(
    "div",
    "text-muted flex items-center gap-3 p-4 text-sm sm:p-5",
  );

  wrapper.setAttribute("role", "status");
  wrapper.setAttribute("aria-live", "polite");

  const spinner = createElement(
    "span",
    "border-border border-t-accent size-4 shrink-0 animate-spin rounded-full border-2",
  );

  spinner.setAttribute("aria-hidden", "true");
  wrapper.append(
    spinner,
    createElement("span", undefined, "Loading scenarios..."),
  );

  return wrapper;
}

function createInboxItem(scenario, index, isSelected, onSelect) {
  const itemNumber = scenario.id ?? index + 1;
  const link = createElement(
    "a",
    isSelected ? SELECTED_ITEM_CLASSES : UNSELECTED_ITEM_CLASSES,
  );

  link.href = `#scenario-${itemNumber}`;
  link.id = `scenario-${itemNumber}`;

  // The dot reflects the signed-in account's saved result when one
  // exists; otherwise the scenario has not been completed yet.
  const status = createElement(
    "span",
    `inbox-status rounded-pill size-2.5 shrink-0 ${STATUS_UNCOMPLETED_CLASSES}`,
  );

  status.title = "Not completed";

  const title = createElement(
    "h2",
    `truncate text-sm ${isSelected ? "font-semibold" : "font-medium"}${
      scenario.completed ? " done" : ""
    }`,
    scenario.title ?? "",
  );
  const description = createElement(
    "p",
    "text-muted mt-1 truncate text-xs",
    scenario.description ?? "",
  );

  const meta = createElement("div", "mt-1.5 flex flex-wrap gap-1.5");
  [scenario.category, scenario.difficulty].forEach((value) => {
    const text = String(value ?? "").trim();
    if (text) {
      meta.append(
        createElement(
          "span",
          "bg-surface-muted text-muted rounded-pill px-2 py-0.5 text-xs",
          text,
        ),
      );
    }
  });

  const content = createElement("div", "min-w-0 flex-1");
  content.append(title, description);
  if (meta.childElementCount > 0) {
    content.append(meta);
  }

  link.append(status, content);
  link.addEventListener("click", (event) => {
    event.preventDefault();
    onSelect(index);
  });

  return link;
}

function renderCta(cta) {
  if (!cta) {
    return null;
  }

  const button = createElement(
    "button",
    "email-cta",
    cta.label ?? "",
  );

  button.type = "button";
  button.id = "email-cta";
  button.dataset.emailPart = "cta";

  // Preserve the CTA URL safely; it is stored as data, not used for navigation.
  const url = typeof cta.url === "string" ? cta.url.trim() : "";
  button.dataset.url = /^https?:\/\//i.test(url) ? url : "";

  return button;
}

function renderAttachments(attachments) {
  const list = document.getElementById("email-attachment-list");

  if (!list) {
    return;
  }

  list.replaceChildren();

  const items = Array.isArray(attachments) ? attachments : [];

  if (items.length === 0) {
    list.append(createElement("p", "text-muted text-sm", "No attachments"));
    return;
  }

  const attachmentList = createElement("ul", "space-y-1 text-sm");

  items.forEach((attachment, index) => {
    const listItem = createElement("li");

    listItem.id = `email-attachment-${index + 1}`;
    listItem.dataset.emailPart = `attachment-${index + 1}`;

    const name = attachment?.name ?? "";
    listItem.append(createElement("span", undefined, name));

    if (attachment?.size) {
      listItem.append(
        createElement("span", "text-muted", ` (${attachment.size})`),
      );
    }

    attachmentList.append(listItem);
  });

  list.append(attachmentList);
}

// Populate the email viewer from a scenario's `email` object.
export function renderScenario(scenario) {
  const email = scenario?.email ?? {};

  setText("email-subject", email.subject);
  markEmailPart("email-subject", "subject");
  setText("email-sender-name", email.senderName);
  markEmailPart("email-sender-name", "senderName");

  // Up to two uppercase initials from the sender name; safe when missing/empty.
  const senderInitials = String(email.senderName ?? "")
    .trim()
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((word) => word.charAt(0).toUpperCase())
    .join("");

  setText("email-avatar", senderInitials);
  setText("email-sender-address", email.senderAddress);
  markEmailPart("email-sender-address", "senderAddress");
  setText("email-timestamp", email.timestamp);
  markEmailPart("email-timestamp", "timestamp");
  setText("email-recipient", email.recipient);
  markEmailPart("email-recipient", "recipient");

  // Rebuild the email body: greeting, every paragraph, optional call-to-action.
  const body = document.getElementById("email-body");

  if (body) {
    body.replaceChildren();

    const greeting = createElement("p", undefined, email.greeting ?? "");
    greeting.id = "email-greeting";
    greeting.dataset.emailPart = "greeting";
    body.append(greeting);

    const paragraphs = Array.isArray(email.paragraphs) ? email.paragraphs : [];

    paragraphs.forEach((text, index) => {
      const paragraph = createElement("p", undefined, text ?? "");
      paragraph.id = `email-paragraph-${index + 1}`;
      paragraph.dataset.emailPart = `paragraph-${index + 1}`;
      body.append(paragraph);
    });

    const cta = renderCta(email.cta);

    if (cta) {
      body.append(cta);
    }
  }

  setText("email-signature-name", email.signatureName);
  markEmailPart("email-signature-name", "signatureName");
  setText("email-signature-company", email.signatureCompany);
  markEmailPart("email-signature-company", "signatureCompany");

  renderAttachments(email.attachments);
}

// Load scenario data, render the inbox, wire up selection, select the first scenario.
export async function renderScenarios() {
  const inboxList = document.getElementById(INBOX_LIST_ID);

  if (!inboxList) {
    return;
  }

  inboxList.replaceChildren(createLoadingIndicator());

  let scenarios;

  try {
    scenarios = await loadScenarioData();
  } catch (error) {
    console.error(error);
    inboxList.replaceChildren(
      createElement(
        "p",
        "message text-danger m-4",
        "Unable to load scenarios. Please try again later.",
      ),
    );
    setText("list-status", "Scenarios unavailable.");
    setText("tally", "");
    return null;
  }

  const items = Array.isArray(scenarios) ? scenarios : [];

  setText("list-status", `${items.length} scenarios available.`);

  let selectedIndex = 0;
  const inboxItems = [];
  const results = new Map();

  function updateTally() {
    const completedCount = items.filter(
      (scenario) => results.get(scenario.id)?.outcome === "complete",
    ).length;

    setText("tally", `${items.length} scenarios, ${completedCount} completed.`);
  }

  function applyResultToInboxItem(index, outcome) {
    const item = inboxItems[index];

    if (!item?.statusElement) {
      return;
    }

    if (!STATUS_RESULT_CLASSES[outcome]) {
      item.statusElement.className = `inbox-status rounded-pill size-2.5 shrink-0 ${STATUS_UNCOMPLETED_CLASSES}`;
      item.statusElement.title = "Not completed";
      return;
    }

    item.statusElement.className = `inbox-status rounded-pill size-2.5 shrink-0 ${STATUS_RESULT_CLASSES[outcome]}`;
    item.statusElement.title = STATUS_RESULT_TITLES[outcome];
  }

  function handleResult(result) {
    const scenario = items[selectedIndex];

    if (!scenario) {
      return;
    }

    const details = {
      selectedPartIds: (result.parts ?? []).map((part) => part.id),
      verdict: result.verdict,
    };

    results.set(scenario.id, { details, outcome: result.outcome });

    // Best-effort persistence: signed-in accounts store the result,
    // anonymous play carries on unchanged if it fails.
    saveScenarioResult(scenario.id, result.outcome, details);

    applyResultToInboxItem(selectedIndex, result.outcome);
    updateTally();
    setText("latest-status", result.message);
  }

  function handleRestart() {
    const scenario = items[selectedIndex];

    if (!scenario) {
      return;
    }

    results.delete(scenario.id);
    clearScenarioResult(scenario.id);
    applyResultToInboxItem(selectedIndex, null);
    updateTally();
    setText("latest-status", `Restarted: ${scenario.title ?? ""}`);
  }

  const emailReview = createEmailReview({
    confirmButton: document.getElementById("email-confirm"),
    feedback: document.getElementById("email-feedback"),
    onRestart: handleRestart,
    onResult: handleResult,
    restartButton: document.getElementById("email-restart"),
    root: document.getElementById("email-content"),
    safeButton: document.getElementById("email-safe"),
    scamButton: document.getElementById("email-scam"),
    selectionControls: document.getElementById("email-selection-controls"),
  });

  updateTally();

  function select(index) {
    selectedIndex = index;

    inboxItems.forEach((item, itemIndex) => {
      const isSelected = itemIndex === selectedIndex;

      item.link.className = isSelected
        ? SELECTED_ITEM_CLASSES
        : UNSELECTED_ITEM_CLASSES;
      item.titleElement.classList.toggle("font-semibold", isSelected);
      item.titleElement.classList.toggle("font-medium", !isSelected);
    });

    const scenario = items[selectedIndex];
    renderScenario(scenario);
    emailReview?.setScenario(scenario);

    const saved = results.get(scenario?.id);
    const restored = saved ? emailReview?.restore(saved.details) : null;

    setText(
      "latest-status",
      restored?.message ?? `Now viewing: ${scenario?.title ?? ""}`,
    );
  }

  inboxList.replaceChildren();

  items.forEach((scenario, index) => {
    const link = createInboxItem(
      scenario,
      index,
      index === selectedIndex,
      select,
    );
    const status = link.querySelector(".inbox-status");
    const title = link.querySelector("h2");

    inboxList.append(link);
    inboxItems.push({ link, statusElement: status, titleElement: title });
  });

  // Restore any results the signed-in account saved earlier.
  const savedResults = await loadSavedScenarioResults();

  items.forEach((scenario, index) => {
    const saved = savedResults.get(scenario.id);

    if (!saved) {
      return;
    }

    results.set(scenario.id, saved);
    applyResultToInboxItem(index, saved.outcome);
  });

  updateTally();

  if (items.length > 0) {
    select(0);
  } else {
    // No scenarios to show.
    inboxList.append(
      createElement("p", "text-muted text-sm", "No scenarios available."),
    );
  }

  return items;
}
