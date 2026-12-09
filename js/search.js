const SEARCH_INPUT_ID = "scenario-search";
const SEARCH_CLEAR_ID = "scenario-search-clear";
const INBOX_LIST_ID = "inbox-list";
const RESULT_COUNT_ID = "result-count";
const NO_RESULTS_ID = "no-results";
const LIST_STATUS_ID = "list-status";

// Flatten the searchable fields of a scenario into one lowercase string.
function searchableText(scenario) {
  const email = scenario?.email ?? {};
  const conversation = scenario?.conversation ?? {};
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
    conversation.senderName,
    conversation.senderNumber,
    conversation.dateLabel,
    ...(Array.isArray(conversation.messages)
      ? conversation.messages.flatMap((message) =>
          Array.isArray(message?.sentences) ? message.sentences : [],
        )
      : []),
    scenario?.page?.url,
    scenario?.page?.title,
    ...(Array.isArray(scenario?.page?.blocks)
      ? scenario.page.blocks.flatMap((block) => [
          block?.text,
          block?.title,
          block?.label,
          block?.url,
          block?.phone,
          block?.alt,
          block?.caption,
          block?.buttonLabel,
          block?.submitLabel,
          ...(Array.isArray(block?.sentences) ? block.sentences : []),
          ...(Array.isArray(block?.fields)
            ? block.fields.flatMap((field) => [
                field?.label,
                field?.placeholder,
              ])
            : []),
        ])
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
      (scenario, index) => String(scenario?.id ?? index + 1) === idMatch[1],
    );
  }

  return items.filter((scenario) => searchableText(scenario).includes(term));
}

export function setupSearch(scenarios) {
  const input = document.getElementById(SEARCH_INPUT_ID);
  const clearButton = document.getElementById(SEARCH_CLEAR_ID);
  const inboxList = document.getElementById(INBOX_LIST_ID);
  const resultCount = document.getElementById(RESULT_COUNT_ID);
  const noResults = document.getElementById(NO_RESULTS_ID);
  const listStatus = document.getElementById(LIST_STATUS_ID);

  if (!input || !inboxList) {
    return;
  }

  const items = Array.isArray(scenarios) ? scenarios : [];
  const links = [...inboxList.querySelectorAll("a[id]")];

  function applySearch() {
    const term = input.value.trim();
    const visible = new Set(filterScenarios(items, term));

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

    if (listStatus) {
      listStatus.textContent = term
        ? `Showing ${visible.size} of ${items.length} scenarios.`
        : `${items.length} scenarios available.`;
    }

    if (noResults) {
      noResults.hidden = !(term && items.length > 0 && visible.size === 0);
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
