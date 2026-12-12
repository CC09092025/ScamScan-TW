import { evaluateEmailReview, REVIEW_OUTCOMES } from "./email-review.js";
import { createEmailPartSelector } from "./email-selector.js";

function capitalize(value) {
  return value.charAt(0).toUpperCase() + value.slice(1);
}

function buildReviewMessage(result, verdict) {
  const flagCount = result.flags.size;

  if (result.outcome === REVIEW_OUTCOMES.COMPLETE) {
    return flagCount === 0
      ? "Completed successfully. You correctly marked this conversation as safe."
      : `Completed successfully. You found all ${flagCount} suspicious items.`;
  }

  if (result.outcome === REVIEW_OUTCOMES.MISSED) {
    return `Suspicious items missed. You found ${result.found.length} of ${flagCount} suspicious items.`;
  }

  const reasons = [];

  if (!result.correctVerdict) {
    reasons.push(
      `You marked this conversation as ${capitalize(verdict)}, but it is ${
        result.expectedVerdict === "scam" ? "a scam" : "safe"
      }.`,
    );
  }

  if (result.extra.length > 0) {
    reasons.push(
      `${result.extra.length} selected ${
        result.extra.length === 1 ? "item is" : "items are"
      } not suspicious.`,
    );
  }

  if (result.missed.length > 0) {
    reasons.push(
      `${result.missed.length} suspicious ${
        result.missed.length === 1 ? "item was" : "items were"
      } missed.`,
    );
  }

  return `Incorrect selections. ${reasons.join(" ")}`;
}

const BONUS_TIERS = {
  bad: {
    label: "Bad response.",
    noteClassName: "border-danger-border bg-danger-soft text-danger",
  },
  moderate: {
    label: "Moderate response.",
    noteClassName: "border-info-border bg-info-soft text-info",
  },
  perfect: {
    label: "Perfect response.",
    noteClassName: "border-play-border bg-play-soft text-play-text",
  },
};

const OUTGOING_BUBBLE_CLASSES =
  "rounded-card border-border bg-surface-muted text-text max-w-[85%] rounded-br-sm border px-4 py-3 text-sm leading-6 wrap-break-word shadow-sm sm:max-w-[75%]";

function bonusResponsesOf(scenario) {
  const responses = scenario?.bonusResponses?.responses;

  if (!Array.isArray(responses)) {
    return [];
  }

  return responses.filter(
    (response) =>
      BONUS_TIERS[response?.tier] && typeof response?.text === "string",
  );
}

function shuffled(values) {
  const copy = [...values];

  for (let index = copy.length - 1; index > 0; index -= 1) {
    const swapIndex = Math.floor(Math.random() * (index + 1));
    [copy[index], copy[swapIndex]] = [copy[swapIndex], copy[index]];
  }

  return copy;
}

export function createMessageReview({
  bonusOptions = null,
  bonusPrompt = null,
  bonusSection = null,
  bonusSendButton = null,
  confirmButton = null,
  feedback = null,
  onBonusResult = null,
  onRestart = null,
  onResult = null,
  restartButton = null,
  root,
  safeButton = null,
  scamButton = null,
  selectionControls = null,
} = {}) {
  let scenario = null;
  let verdict = null;
  let locked = false;
  let selectedBonusResponse = null;
  let bonusSubmitted = false;
  let bonusAppendedElements = [];

  function hideFeedback() {
    if (feedback) {
      feedback.hidden = true;
      feedback.textContent = "";
    }
  }

  function removeAppendedBonusExchange() {
    bonusAppendedElements.forEach((element) => element.remove());
    bonusAppendedElements = [];
  }

  function syncBonusSection() {
    if (!bonusSection) {
      return;
    }

    // Visible from the start whenever the scenario offers bonus responses.
    bonusSection.hidden = bonusResponsesOf(scenario).length === 0;
  }

  function renderBonusOptions() {
    if (!bonusOptions) {
      return;
    }

    removeAppendedBonusExchange();
    selectedBonusResponse = null;
    bonusSubmitted = false;

    if (bonusSendButton) {
      bonusSendButton.disabled = true;
      bonusSendButton.textContent = "Send response";
    }

    bonusOptions.replaceChildren();

    if (bonusPrompt) {
      bonusPrompt.textContent =
        scenario?.bonusResponses?.prompt ?? "How should you respond?";
    }

    shuffled(bonusResponsesOf(scenario)).forEach((response) => {
      const label = document.createElement("label");
      label.className = "flex cursor-pointer";

      const input = document.createElement("input");
      input.type = "radio";
      input.name = "message-bonus-response";
      input.value = response.tier;
      input.className = "peer sr-only";

      const pill = document.createElement("span");
      pill.className =
        "border-border-strong bg-surface text-text hover:border-accent flex-1 rounded-pill border px-4 py-2 text-sm font-medium transition-colors peer-checked:border-accent peer-checked:bg-accent peer-checked:text-on-accent peer-checked:font-semibold peer-focus-visible:outline-accent peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2";
      pill.textContent = response.text;

      label.append(input, pill);
      bonusOptions.append(label);
    });
  }

  // Selecting a response only stages it; nothing is evaluated yet.
  function handleBonusChange(event) {
    if (locked) {
      return;
    }

    const input = event.target.closest("input[name='message-bonus-response']");

    if (!input?.checked || bonusSubmitted) {
      return;
    }

    selectedBonusResponse =
      bonusResponsesOf(scenario).find(
        (candidate) => candidate.tier === input.value,
      ) ?? null;

    if (bonusSendButton) {
      bonusSendButton.disabled = !selectedBonusResponse;
    }
  }

  // On submit, the chosen response is appended to the conversation as a new
  // outgoing message, followed by the system's evaluation of it. An
  // "Ignore" response sends nothing, so it gets a muted system marker
  // instead of a sent bubble.
  function appendBonusExchange(response, tier) {
    const conversation = root?.querySelector("#message-conversation");

    if (!conversation || !bonusSection) {
      return;
    }

    const row = document.createElement("div");
    const isIgnore = response.text.trim().toLowerCase() === "ignore";

    if (isIgnore) {
      row.className = "flex justify-center";

      const marker = document.createElement("p");
      marker.className =
        "border-border-strong text-muted rounded-pill border border-dashed px-4 py-2 text-center text-sm italic";
      marker.textContent = "Ignored — no response sent";

      row.append(marker);
    } else {
      row.className = "flex justify-end";

      const bubble = document.createElement("div");
      bubble.className = OUTGOING_BUBBLE_CLASSES;

      const text = document.createElement("p");
      text.textContent = response.text;

      const time = document.createElement("span");
      time.className = "text-muted mt-2 block text-right text-xs";
      time.textContent = new Date().toLocaleTimeString([], {
        hour: "numeric",
        minute: "2-digit",
      });

      bubble.append(text, time);
      row.append(bubble);
    }

    const noteRow = document.createElement("div");
    noteRow.className = "flex justify-center";

    const note = document.createElement("p");
    note.className = `max-w-[85%] rounded-card border px-4 py-3 text-sm leading-6 shadow-sm sm:max-w-[75%] ${tier.noteClassName}`;
    note.textContent = [tier.label, response.explanation]
      .filter(Boolean)
      .join(" ");

    noteRow.append(note);
    bonusSection.before(row, noteRow);
    bonusAppendedElements.push(row, noteRow);

    conversation.scrollTop = conversation.scrollHeight;
  }

  function handleBonusSend() {
    if (locked || !selectedBonusResponse || bonusSubmitted) {
      return;
    }

    const tier = BONUS_TIERS[selectedBonusResponse.tier];

    if (!tier) {
      return;
    }

    bonusSubmitted = true;

    bonusOptions
      ?.querySelectorAll("input[name='message-bonus-response']")
      .forEach((input) => {
        input.disabled = true;
      });

    if (bonusSendButton) {
      bonusSendButton.disabled = true;
      bonusSendButton.textContent = "Response sent";
    }

    appendBonusExchange(selectedBonusResponse, tier);

    if (typeof onBonusResult === "function") {
      onBonusResult({
        response: selectedBonusResponse,
        scenario,
        tier: selectedBonusResponse.tier,
      });
    }
  }

  function showFeedback(result, message) {
    if (!feedback) {
      return;
    }

    feedback.hidden = false;
    feedback.classList.remove("text-danger", "text-info", "text-play-text");
    feedback.classList.add(
      result.outcome === REVIEW_OUTCOMES.COMPLETE
        ? "text-play-text"
        : result.outcome === REVIEW_OUTCOMES.MISSED
          ? "text-info"
          : "text-danger",
    );
    feedback.textContent = message;
  }

  function setLocked(value) {
    locked = Boolean(value);
    selector?.setLocked(locked);

    scamButton?.setAttribute("aria-pressed", String(verdict === "scam"));
    safeButton?.setAttribute("aria-pressed", String(verdict === "safe"));
    if (scamButton) scamButton.disabled = locked;
    if (safeButton) safeButton.disabled = locked;
    if (confirmButton) {
      confirmButton.hidden = locked;
      confirmButton.classList.toggle("hidden", locked);
    }
    if (restartButton) {
      restartButton.hidden = !locked;
      restartButton.classList.toggle("hidden", !locked);
    }

    bonusOptions
      ?.querySelectorAll("input[name='message-bonus-response']")
      .forEach((input) => {
        input.disabled = locked || bonusSubmitted;
      });
    if (bonusSendButton && !bonusSubmitted) {
      bonusSendButton.disabled = locked || !selectedBonusResponse;
    }

    selector?.update();
  }

  function updateVerdictButtons() {
    setLocked(locked);
  }

  function handleConfirm(parts) {
    if (!scenario || !verdict || locked) {
      return;
    }

    const result = evaluateEmailReview({ parts, scenario, verdict });
    const message = buildReviewMessage(result, verdict);

    setLocked(true);
    showFeedback(result, message);

    if (typeof onResult === "function") {
      onResult({ ...result, message, parts, scenario, verdict });
    }
  }

  const selector = createEmailPartSelector({
    canConfirm: () => verdict !== null,
    confirmButton,
    controls: selectionControls,
    onChange: hideFeedback,
    onSubmit: handleConfirm,
    root,
  });

  function setVerdict(nextVerdict) {
    if (locked) {
      return;
    }

    verdict = verdict === nextVerdict ? null : nextVerdict;
    hideFeedback();
    updateVerdictButtons();
  }

  function handleScamClick() {
    setVerdict("scam");
  }

  function handleSafeClick() {
    setVerdict("safe");
  }

  function restart() {
    if (typeof onRestart === "function") {
      onRestart();
    }
    verdict = null;
    renderBonusOptions();
    syncBonusSection();
    setLocked(false);
    selector?.setEmail(scenario?.conversation);
    updateVerdictButtons();
    hideFeedback();
  }

  function restore(saved) {
    if (!scenario || !saved || typeof saved !== "object") {
      return null;
    }

    const nextVerdict =
      saved.verdict === "scam" || saved.verdict === "safe" ? saved.verdict : null;
    const selectedPartIds = Array.isArray(saved.selectedPartIds)
      ? saved.selectedPartIds
      : [];

    if (!nextVerdict) {
      return null;
    }

    verdict = nextVerdict;
    selector?.setEmail(scenario?.conversation);
    selector?.setSelectedIds(selectedPartIds);
    renderBonusOptions();
    syncBonusSection();

    // Restore the chosen bonus response (if any) without re-firing callbacks.
    if (saved.bonusResponseTier) {
      const response = bonusResponsesOf(scenario).find(
        (candidate) => candidate.tier === saved.bonusResponseTier,
      );
      const tier = response ? BONUS_TIERS[response.tier] : null;

      if (response && tier) {
        selectedBonusResponse = response;
        bonusSubmitted = true;

        bonusOptions
          ?.querySelectorAll("input[name='message-bonus-response']")
          .forEach((input) => {
            const match = input.value === response.tier;
            input.checked = match;
            input.disabled = true;
          });

        if (bonusSendButton) {
          bonusSendButton.disabled = true;
          bonusSendButton.textContent = "Response sent";
        }

        appendBonusExchange(response, tier);
      }
    }

    setLocked(true);

    const parts = selector?.getSelectedParts?.() ?? [];
    const result = evaluateEmailReview({ parts, scenario, verdict });
    const message = buildReviewMessage(result, verdict);
    showFeedback(result, message);

    return { message, result };
  }

  function setScenario(nextScenario) {
    scenario = nextScenario ?? null;
    verdict = null;
    renderBonusOptions();
    syncBonusSection();
    setLocked(false);
    selector?.setEmail(scenario?.conversation);
    updateVerdictButtons();
    hideFeedback();
  }

  function destroy() {
    scamButton?.removeEventListener("click", handleScamClick);
    safeButton?.removeEventListener("click", handleSafeClick);
    restartButton?.removeEventListener("click", restart);
    bonusOptions?.removeEventListener("change", handleBonusChange);
    bonusSendButton?.removeEventListener("click", handleBonusSend);
    selector?.destroy();
  }

  scamButton?.addEventListener("click", handleScamClick);
  safeButton?.addEventListener("click", handleSafeClick);
  restartButton?.addEventListener("click", restart);
  bonusOptions?.addEventListener("change", handleBonusChange);
  bonusSendButton?.addEventListener("click", handleBonusSend);
  updateVerdictButtons();

  return { destroy, getVerdict: () => verdict, restart, restore, setScenario };
}
