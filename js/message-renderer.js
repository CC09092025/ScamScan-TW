import { loadScenarioData } from "./data-loader.js";
import { createMessageReview } from "./message-review.js";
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

const INCOMING_BUBBLE_CLASSES =
  "rounded-card border-border bg-surface max-w-[85%] rounded-bl-sm border px-4 py-3 text-sm leading-6 wrap-break-word shadow-sm sm:max-w-[75%]";
const OUTGOING_BUBBLE_CLASSES =
  "rounded-card border-border bg-surface-muted text-text max-w-[85%] rounded-br-sm border px-4 py-3 text-sm leading-6 wrap-break-word shadow-sm sm:max-w-[75%]";

// Populate a single element with plain text (never interpreted as HTML).
function setText(id, value) {
  const element = document.getElementById(id);

  if (element) {
    element.textContent = value ?? "";
  }
}

// Mark an element as a selectable part of the conversation. The attribute
// name is shared with the email selector, which keys off it.
function markPart(id, part) {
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

  // `completed` does not tell us whether the scenario was passed, missed, or
  // failed. Without progress tracking we can't show an accurate result.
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

function messageId(message, index) {
  return /^m\d+$/.test(message?.id ?? "") ? message.id : `m${index + 1}`;
}

function renderBubble(message, index) {
  const isOutgoing = message?.direction === "outgoing";
  const row = createElement(
    "div",
    isOutgoing ? "flex justify-end" : "flex justify-start",
  );
  const bubble = createElement(
    "div",
    isOutgoing ? OUTGOING_BUBBLE_CLASSES : INCOMING_BUBBLE_CLASSES,
  );

  const paragraph = createElement("p");
  const sentences = Array.isArray(message?.sentences) ? message.sentences : [];

  sentences.forEach((sentence, sentenceIndex) => {
    if (sentenceIndex > 0) {
      paragraph.append(document.createTextNode(" "));
    }

    if (isOutgoing) {
      paragraph.append(document.createTextNode(sentence ?? ""));
      return;
    }

    const span = createElement("span", undefined, sentence ?? "");
    span.dataset.emailPart = `${messageId(message, index)}-s${sentenceIndex + 1}`;
    paragraph.append(span);
  });

  const time = createElement(
    "span",
    "text-muted mt-2 block text-right text-xs",
    message?.timestamp ?? "",
  );

  bubble.append(paragraph, time);
  row.append(bubble);

  return row;
}

function renderConversation(conversation) {
  const container = document.getElementById("message-conversation");

  if (!container) {
    return;
  }

  // The bonus block lives at the end of this scrollable thread, so detach
  // it before rebuilding the bubbles and re-append it afterwards. Keeping
  // it inside the conversation means the message card keeps its full height.
  const bonus = document.getElementById("message-bonus");
  bonus?.remove();

  container.replaceChildren();

  const separator = createElement("div", "flex justify-center");
  separator.append(
    createElement(
      "span",
      "rounded-pill bg-border text-muted px-3 py-1 text-xs",
      conversation.dateLabel ?? "Today",
    ),
  );
  container.append(separator);

  const messages = Array.isArray(conversation.messages)
    ? conversation.messages
    : [];

  if (messages.length === 0) {
    const row = createElement("div", "flex justify-start");
    row.append(
      createElement("div", INCOMING_BUBBLE_CLASSES, "No messages available."),
    );
    container.append(row);
  } else {
    messages.forEach((message, index) => {
      container.append(renderBubble(message, index));
    });
  }

  if (bonus) {
    container.append(bonus);
  }

  // Keep the latest message in view when a conversation loads.
  container.scrollTop = container.scrollHeight;
}

// Populate the message viewer from a scenario's `conversation` object.
export function renderScenario(scenario) {
  const conversation = scenario?.conversation ?? {};

  setText("message-sender-name", conversation.senderName);
  markPart("message-sender-name", "senderName");
  setText("message-sender-number", conversation.senderNumber);
  markPart("message-sender-number", "senderNumber");
  setText("message-timestamp", conversation.dateLabel ?? "Today");
  markPart("message-timestamp", "timestamp");

  // Up to two uppercase initials from the sender name; safe when missing.
  const senderInitials = String(conversation.senderName ?? "")
    .trim()
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((word) => word.charAt(0).toUpperCase())
    .join("");

  setText("message-avatar", senderInitials);
  renderConversation(conversation);
}

// Load scenario data, render the list, wire up selection, select the first.
export async function renderMessageScenarios() {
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

    const previous = results.get(scenario.id);
    const details = {
      bonusResponseTier: previous?.details?.bonusResponseTier ?? null,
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

  function handleBonusResult({ tier }) {
    const scenario = items[selectedIndex];
    const saved = scenario ? results.get(scenario.id) : null;

    // Persist the chosen response alongside the locked scenario result.
    if (scenario && saved) {
      const details = {
        ...saved.details,
        bonusResponseTier: tier,
      };
      results.set(scenario.id, { ...saved, details });
      saveScenarioResult(scenario.id, saved.outcome, details);
    }

    setText(
      "latest-status",
      `${saved?.outcome ?? ""} Bonus: chose the ${tier} response.`.trim(),
    );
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

  const messageReview = createMessageReview({
    bonusOptions: document.getElementById("message-bonus-options"),
    bonusPrompt: document.getElementById("message-bonus-prompt"),
    bonusSection: document.getElementById("message-bonus"),
    bonusSendButton: document.getElementById("message-bonus-send"),
    confirmButton: document.getElementById("message-confirm"),
    feedback: document.getElementById("message-feedback"),
    onBonusResult: handleBonusResult,
    onRestart: handleRestart,
    onResult: handleResult,
    restartButton: document.getElementById("message-restart"),
    root: document.getElementById("message-content"),
    safeButton: document.getElementById("message-safe"),
    scamButton: document.getElementById("message-scam"),
    selectionControls: document.getElementById("message-selection-controls"),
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
    messageReview?.setScenario(scenario);

    const saved = results.get(scenario?.id);
    const restored = saved ? messageReview?.restore(saved.details) : null;

    const bonusSuffix =
      saved?.details?.bonusResponseTier
        ? ` Bonus: chose the ${saved.details.bonusResponseTier} response.`
        : "";

    setText(
      "latest-status",
      restored?.message
        ? `${restored.message}${bonusSuffix}`
        : `Now viewing: ${scenario?.title ?? ""}`,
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
    inboxList.append(
      createElement("p", "text-muted text-sm", "No scenarios available."),
    );
  }

  return items;
}
