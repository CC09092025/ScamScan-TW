import { loadScenarioData } from "./data-loader.js";
import { renderWebsitePage } from "./website-blocks.js";

const INBOX_LIST_ID = "inbox-list";

const BASE_ITEM_CLASSES = "flex items-center gap-3 px-4 py-3 sm:px-5 sm:py-4";
const SELECTED_ITEM_CLASSES = `${BASE_ITEM_CLASSES} bg-surface-muted`;
const UNSELECTED_ITEM_CLASSES = `${BASE_ITEM_CLASSES} hover:bg-bg transition-colors`;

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

function createInboxItem(scenario, index, isSelected, onSelect) {
  const itemNumber = scenario.id ?? index + 1;
  const link = createElement(
    "a",
    isSelected ? SELECTED_ITEM_CLASSES : UNSELECTED_ITEM_CLASSES,
  );

  link.href = `#scenario-${itemNumber}`;
  link.id = `scenario-${itemNumber}`;

  const status = createElement(
    "span",
    "inbox-status rounded-pill bg-status-unplayed size-2.5 shrink-0",
  );
  status.title = "Not completed";

  const title = createElement(
    "h2",
    `truncate text-sm ${isSelected ? "font-semibold" : "font-medium"}`,
    scenario.title ?? "",
  );
  const description = createElement(
    "p",
    "text-muted mt-1 truncate text-xs",
    scenario.description ?? "",
  );

  const content = createElement("div", "min-w-0 flex-1");
  content.append(title, description);
  link.append(status, content);
  link.addEventListener("click", (event) => {
    event.preventDefault();
    onSelect(index);
  });

  return link;
}

// Preview renderer: loads scenario data and renders the selected scenario's
// page (URL, title, blocks) into the mock browser. Gameplay wiring
// (selection, verdict, review) plugs into these same parts later.
export async function renderWebsiteScenarios() {
  const inboxList = document.getElementById(INBOX_LIST_ID);

  if (!inboxList) {
    return;
  }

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
  const inboxItems = [];

  setText("list-status", `${items.length} scenarios available.`);
  setText("tally", `${items.length} scenarios, 0 completed.`);

  function select(index) {
    inboxItems.forEach((item, itemIndex) => {
      const isSelected = itemIndex === index;

      item.link.className = isSelected
        ? SELECTED_ITEM_CLASSES
        : UNSELECTED_ITEM_CLASSES;
      item.titleElement.classList.toggle("font-semibold", isSelected);
      item.titleElement.classList.toggle("font-medium", !isSelected);
    });

    renderWebsitePage(items[index]?.page);
    setText("latest-status", `Now viewing: ${items[index]?.title ?? ""}`);
  }

  inboxList.replaceChildren();

  items.forEach((scenario, index) => {
    const link = createInboxItem(scenario, index, index === 0, select);

    inboxList.append(link);
    inboxItems.push({
      link,
      titleElement: link.querySelector("h2"),
    });
  });

  if (items.length > 0) {
    select(0);
  } else {
    inboxList.append(
      createElement("p", "text-muted text-sm", "No scenarios available."),
    );
  }

  return items;
}
