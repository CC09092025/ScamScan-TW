const SEARCH_INPUT_ID = "scenario-search";
const SEARCH_CLEAR_ID = "scenario-search-clear";
const INBOX_LIST_ID = "inbox-list";
const RESULT_COUNT_ID = "result-count";

// Flatten the searchable fields of a scenario into one lowercase string.
function searchableText(scenario) {
  const email = scenario?.email ?? {};
  const values = [
    scenario?.title,
    scenario?.description,
    scenario?.category,
    scenario?.difficulty,
    email.subject,
    email.senderName,
    email.senderAddress,
    email.recipient,
    email.greeting,
    ...(Array.isArray(email.paragraphs) ? email.paragraphs : []),
    email.signatureName,
    email.signatureCompany,
    ...(Array.isArray(email.attachments)
      ? email.attachments.map((attachment) => attachment?.name)
      : []),
  ];

  return values
    .map((value) => String(value ?? ""))
    .join(" ")
    .toLowerCase();
}

// Returns a new array; the original scenario data is never modified.
export function filterScenarios(scenarios, query) {
  const term = String(query ?? "")
    .trim()
    .toLowerCase();
  const items = Array.isArray(scenarios) ? scenarios : [];

  if (!term) {
    return [...items];
  }

  // ":id=5" matches scenario id 5 (or its position when no id is present).
  const idMatch = term.match(/^:id=(\d+)$/i);

  if (idMatch) {
    return items.filter(
      (scenario, index) =>
        String(scenario?.id ?? index + 1) === idMatch[1],
    );
  }

  return items.filter((scenario) => searchableText(scenario).includes(term));
}

export function setupSearch(scenarios) {
  const input = document.getElementById(SEARCH_INPUT_ID);
  const clearButton = document.getElementById(SEARCH_CLEAR_ID);
  const inboxList = document.getElementById(INBOX_LIST_ID);
  const resultCount = document.getElementById(RESULT_COUNT_ID);

  if (!input || !inboxList) {
    return;
  }

  const items = Array.isArray(scenarios) ? scenarios : [];
  const links = [...inboxList.querySelectorAll("a[id]")];
  let noResultsMessage = null;

  function applySearch() {
    const term = input.value.trim();
    const visible = new Set(filterScenarios(items, term));

    noResultsMessage?.remove();
    noResultsMessage = null;

    // Inbox items are in the same order as the original scenario array.
    links.forEach((link, index) => {
      link.hidden = !visible.has(items[index]);
    });

    clearButton?.classList.toggle("hidden", term.length === 0);

    if (resultCount) {
      resultCount.textContent = `${visible.size} ${
        visible.size === 1 ? "result" : "results"
      }`;
    }

    if (term && items.length > 0 && visible.size === 0) {
      noResultsMessage = document.createElement("p");
      noResultsMessage.className = "text-muted p-4 text-sm sm:p-5";
      noResultsMessage.setAttribute("aria-live", "polite");
      inboxList.append(noResultsMessage);
      noResultsMessage.textContent = "No matching scenarios found.";
    }
  }

  input.addEventListener("input", applySearch);

  clearButton?.addEventListener("click", () => {
    input.value = "";
    applySearch();
    input.focus();
  });

  applySearch();
}
