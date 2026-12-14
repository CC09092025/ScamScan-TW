const STATUS_LABELS = {
  complete: "Completed successfully",
  incorrect: "Incorrect selections",
  missed: "Suspicious items missed",
  not_completed: "Not completed",
};

const STATUS_CLASSES = {
  complete: "bg-play-soft text-play-text border-play-border",
  incorrect: "bg-danger-soft text-danger border-danger-border",
  missed: "bg-info-soft text-info border-info-border",
  not_completed: "bg-surface-muted text-muted border-border",
};

function byId(id) {
  return document.getElementById(id);
}

function setText(id, value) {
  const element = byId(id);

  if (element) {
    element.textContent = value ?? "";
  }
}

function setVisible(element, visible) {
  if (!element) return;
  element.hidden = !visible;
  element.classList.toggle("hidden", !visible);
}

function show(id, visible) {
  setVisible(byId(id), visible);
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

function formatDate(value) {
  if (!value) return "—";

  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return "—";

  return date.toLocaleString();
}

function statusPill(status) {
  const key = STATUS_LABELS[status] ? status : "not_completed";
  const pill = createElement(
    "span",
    `inline-flex w-48 justify-center rounded-pill border px-2.5 py-1 text-center text-xs font-semibold whitespace-nowrap ${STATUS_CLASSES[key]}`,
    STATUS_LABELS[key],
  );
  return pill;
}

async function fetchJson(url) {
  const response = await fetch(url);
  const contentType = response.headers.get("content-type") ?? "";

  if (!contentType.includes("application/json")) {
    return { data: null, ok: false, status: response.status };
  }

  const data = await response.json().catch(() => null);
  return { data, ok: response.ok, status: response.status };
}

function scenarioTypeLabel(type) {
  const labels = {
    email: "Email",
    "text-messages": "Text messages",
    websites: "Websites",
  };

  return labels[type] ?? type ?? "—";
}

function submissionTypeLabel(type) {
  const labels = {
    email: "Email",
    investments: "Investments",
    "job-offers": "Job offers",
    "online-listings": "Online listings",
    "phone-calls": "Phone calls",
    "qr-codes": "QR codes",
    "social-media": "Social media",
    text: "Text messages",
    websites: "Websites",
  };

  return labels[type] ?? type ?? "—";
}

function renderSubmissions(submissions, { onDelete } = {}) {
  const body = byId("submissions-body");
  const table = byId("submissions-table");
  const empty = byId("submissions-empty");

  if (!body || !table || !empty) return;

  body.replaceChildren();

  const items = Array.isArray(submissions) ? submissions : [];

  if (items.length === 0) {
    setVisible(table, false);
    setVisible(empty, true);
    return;
  }

  items.forEach((submission) => {
    const row = createElement("tr");
    const actions = createElement("td", "py-3");
    const actionsWrap = createElement("div", "flex flex-wrap gap-2");

    if (submission.status === "pending") {
      const edit = createElement(
        "a",
        "btn-secondary inline-flex items-center justify-center rounded-control border-2 px-3 py-1.5 text-xs font-semibold transition-colors",
        "Edit",
      );
      edit.href = `/submit/?edit=${encodeURIComponent(submission.id)}`;
      actionsWrap.append(edit);
    }

    const del = createElement(
      "button",
      "btn-danger inline-flex min-h-11 min-w-11 items-center justify-center rounded-control border-2 border-danger-border px-3 py-1.5 text-xs font-semibold transition-colors",
      "Delete",
    );
    del.type = "button";
    del.addEventListener("click", () => {
      if (typeof onDelete === "function") onDelete(submission, del);
    });
    actionsWrap.append(del);
    actions.append(actionsWrap);

    row.append(
      createElement("td", "py-3 pr-4 font-medium text-text", submission.name ?? "—"),
      createElement("td", "py-3 pr-4 text-muted", submissionTypeLabel(submission.type)),
      createElement("td", "py-3 pr-4 text-muted", submission.isScam ? "Scam" : "Legitimate"),
      createElement("td", "py-3 pr-4 text-muted capitalize", submission.status ?? "pending"),
      createElement("td", "py-3 pr-4 text-muted", formatDate(submission.submittedAt)),
      actions,
    );

    body.append(row);
  });

  setVisible(empty, false);
  setVisible(table, true);
}

function renderProgress(scenarios, results) {
  const body = byId("progress-body");
  const table = byId("progress-table");
  const summary = byId("progress-summary");
  const tabs = byId("progress-tabs");
  const empty = byId("progress-empty");

  if (!body || !table || !tabs) return;

  const items = Array.isArray(scenarios) ? scenarios : [];
  const resultMap = results instanceof Map ? results : new Map();

  let completed = 0;
  let correct = 0;

  items.forEach((scenario) => {
    const status = resultMap.get(scenario.id)?.outcome ?? "not_completed";
    if (status !== "not_completed") completed += 1;
    if (status === "complete") correct += 1;
  });

  if (summary) {
    summary.textContent =
      items.length === 0
        ? "No scenarios available."
        : `${correct} of ${items.length} scenarios completed successfully (${completed} attempted).`;
  }

  const types = [];
  items.forEach((scenario) => {
    if (!types.includes(scenario.scenarioType)) {
      types.push(scenario.scenarioType);
    }
  });

  let activeType = types[0] ?? null;

  function renderCategoryBar() {
    const label = byId("progress-category-label");
    const count = byId("progress-category-count");
    const track = byId("progress-category-track");
    const completeFill = byId("progress-category-fill-complete");
    const missedFill = byId("progress-category-fill-missed");
    const incorrectFill = byId("progress-category-fill-incorrect");
    const visibleItems = items.filter((scenario) => scenario.scenarioType === activeType);

    let completeCount = 0;
    let missedCount = 0;
    let incorrectCount = 0;

    visibleItems.forEach((scenario) => {
      const outcome = resultMap.get(scenario.id)?.outcome;
      if (outcome === "complete") completeCount += 1;
      if (outcome === "missed") missedCount += 1;
      if (outcome === "incorrect") incorrectCount += 1;
    });

    const total = visibleItems.length;
    const doneCount = completeCount + missedCount + incorrectCount;
    const pct = (value) => (total === 0 ? 0 : (value / total) * 100);

    if (label) label.textContent = activeType ? `${scenarioTypeLabel(activeType)} progress` : "Progress";
    if (count) count.textContent = `${doneCount} / ${total} completed`;
    if (track) {
      track.setAttribute(
        "aria-label",
        `${scenarioTypeLabel(activeType)} progress: ${completeCount} completed, ${missedCount} missed, ${incorrectCount} incorrect, ${total - doneCount} not completed`,
      );
    }
    if (completeFill) completeFill.style.width = `${pct(completeCount)}%`;
    if (missedFill) missedFill.style.width = `${pct(missedCount)}%`;
    if (incorrectFill) incorrectFill.style.width = `${pct(incorrectCount)}%`;
  }

  function renderTable() {
    body.replaceChildren();

    const visibleItems = items.filter((scenario) => scenario.scenarioType === activeType);

    visibleItems.forEach((scenario) => {
      const status = resultMap.get(scenario.id)?.outcome ?? "not_completed";
      const row = createElement("tr");
      const statusCell = createElement("td", "py-3");
      statusCell.append(statusPill(status));

      row.append(
        createElement("td", "py-3 pr-4 font-medium text-text", scenario.title ?? "—"),
        createElement("td", "py-3 pr-4 text-muted capitalize", scenario.difficulty ?? "—"),
        statusCell,
      );

      body.append(row);
    });

    setVisible(table, visibleItems.length > 0);
    setVisible(empty, visibleItems.length === 0 && types.length > 0);
    renderCategoryBar();
  }

  function renderTabs() {
    tabs.replaceChildren();

    types.forEach((type) => {
      const typeItems = items.filter((scenario) => scenario.scenarioType === type);
      const typeCorrect = typeItems.filter(
        (scenario) => resultMap.get(scenario.id)?.outcome === "complete",
      ).length;
      const isActive = type === activeType;

      const button = createElement(
        "button",
        isActive
          ? "btn-primary rounded-pill px-4 py-2 text-sm"
          : "btn-secondary rounded-pill px-4 py-2 text-sm",
        `${scenarioTypeLabel(type)} (${typeCorrect}/${typeItems.length})`,
      );
      button.type = "button";
      button.setAttribute("role", "tab");
      button.setAttribute("aria-selected", String(isActive));
      button.addEventListener("click", () => {
        activeType = type;
        renderTabs();
        renderTable();
      });

      tabs.append(button);
    });
  }

  setVisible(byId("progress-category-bar"), types.length > 0);
  renderTabs();
  renderTable();
}

async function loadAccountPage() {
  const loginLink = byId("account-login-link");

  if (loginLink) {
    loginLink.href = `/login/?next=${encodeURIComponent(window.location.pathname)}`;
  }

  const me = await fetchJson("/api/auth/me");

  if (!me.ok || !me.data) {
    show("account-loading", false);
    show("account-gate", true);
    return;
  }

  const [submissionsResult, resultsResult, ...scenarioResults] = await Promise.all([
    fetchJson("/api/submissions"),
    fetchJson("/api/scenario-results"),
    fetchJson("/api/scenarios?type=email"),
    fetchJson("/api/scenarios?type=text-messages"),
    fetchJson("/api/scenarios?type=websites"),
  ]);

  const scenarioTypes = ["email", "text-messages", "websites"];
  const scenarios = scenarioResults.flatMap((result, index) => {
    const items = Array.isArray(result.data) ? result.data : [];

    return items.map((scenario) => ({
      ...scenario,
      scenarioType: scenarioTypes[index],
    }));
  });

  scenarios.sort((a, b) => {
    const typeCompare = String(a.scenarioType).localeCompare(String(b.scenarioType));
    if (typeCompare !== 0) return typeCompare;
    return (a.id ?? 0) - (b.id ?? 0);
  });

  const results = new Map();
  const resultItems = Array.isArray(resultsResult.data) ? resultsResult.data : [];

  resultItems.forEach((row) => {
    const id = Number(row?.scenarioId);
    const outcome = row?.outcome;

    if (Number.isInteger(id) && typeof outcome === "string") {
      results.set(id, { outcome });
    }
  });

  async function deleteSubmission(submission, button) {
    if (!submission?.id) return;
    const ok = window.confirm(`Delete "${submission.name ?? "this submission"}"? This cannot be undone.`);
    if (!ok) return;

    if (button) {
      button.disabled = true;
      button.textContent = "Deleting…";
    }

    const status = byId("submissions-status");
    if (status) {
      status.textContent = "";
      setVisible(status, false);
    }

    try {
      const response = await fetch(`/api/submissions/${encodeURIComponent(submission.id)}`, {
        method: "DELETE",
      });

      if (!response.ok) {
        throw new Error("delete failed");
      }

      const refreshed = await fetchJson("/api/submissions");
      renderSubmissions(refreshed.ok ? refreshed.data : [], { onDelete: deleteSubmission });
    } catch (error) {
      console.error(error);
      if (button) {
        button.disabled = false;
        button.textContent = "Delete";
      }
      if (status) {
        status.textContent = "Could not delete the submission. Please try again.";
        setVisible(status, true);
      }
    }
  }

  setText("account-username", me.data.username ?? "—");
  setText("account-email", me.data.email ?? "—");
  renderSubmissions(submissionsResult.ok ? submissionsResult.data : [], { onDelete: deleteSubmission });
  renderProgress(scenarios, results);

  show("account-loading", false);
  show("account-content", true);
}

loadAccountPage().catch((error) => {
  console.error(error);
  show("account-loading", false);
  show("account-gate", true);
});
