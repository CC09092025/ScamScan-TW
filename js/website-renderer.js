import { loadScenarioData } from "./data-loader.js";
import {
  clearScenarioResult,
  loadSavedScenarioResults,
  saveScenarioResult,
} from "./scenario-results.js";
import { renderWebsitePage } from "./website-blocks.js";
import { createWebsiteReview } from "./website-review.js";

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

function setText(id, value) {
  const element = document.getElementById(id);

  if (element) {
    element.textContent = value ?? "";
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

// Populate the mock-browser page from a scenario's `page` object and wire
// up verdict selection, suspicious-part detection, and review feedback.
export async function renderWebsiteScenarios() {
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

  const websiteReview = createWebsiteReview({
    confirmButton: document.getElementById("website-confirm"),
    feedback: document.getElementById("website-feedback"),
    onRestart: handleRestart,
    onResult: handleResult,
    restartButton: document.getElementById("website-restart"),
    root: document.getElementById("website-content"),
    safeButton: document.getElementById("website-safe"),
    scamButton: document.getElementById("website-scam"),
    selectionControls: document.getElementById("website-selection-controls"),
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
    renderWebsitePage(scenario?.page);
    websiteReview?.setScenario(scenario);

    const saved = results.get(scenario?.id);
    const restored = saved ? websiteReview?.restore(saved.details) : null;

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
    inboxList.append(
      createElement("p", "text-muted text-sm", "No scenarios available."),
    );
    renderWebsitePage(null);
  }

  return items;
}
