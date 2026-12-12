import { createEmailPartSelector } from "./email-selector.js";

export const REVIEW_OUTCOMES = {
  COMPLETE: "complete",
  INCORRECT: "incorrect",
  MISSED: "missed",
};

function capitalize(value) {
  return value.charAt(0).toUpperCase() + value.slice(1);
}

export function evaluateEmailReview({ parts, scenario, verdict }) {
  const flags = new Set(
    (scenario?.redFlags ?? []).map((redFlag) => redFlag?.field).filter(Boolean),
  );
  const selected = new Set((parts ?? []).map((part) => part.id));
  const expectedVerdict = scenario?.isScam ? "scam" : "safe";
  const correctVerdict = verdict === expectedVerdict;
  const extra = [...selected].filter((id) => !flags.has(id));
  const found = [...flags].filter((id) => selected.has(id));
  const missed = [...flags].filter((id) => !selected.has(id));

  let outcome = REVIEW_OUTCOMES.COMPLETE;

  if (!correctVerdict || extra.length > 0) {
    outcome = REVIEW_OUTCOMES.INCORRECT;
  } else if (missed.length > 0) {
    outcome = REVIEW_OUTCOMES.MISSED;
  }

  return {
    correctVerdict,
    expectedVerdict,
    extra,
    flags,
    found,
    missed,
    outcome,
    selected,
  };
}

function buildReviewMessage(result, verdict) {
  const flagCount = result.flags.size;

  if (result.outcome === REVIEW_OUTCOMES.COMPLETE) {
    return flagCount === 0
      ? "Completed successfully. You correctly marked this email as safe."
      : `Completed successfully. You found all ${flagCount} suspicious parts.`;
  }

  if (result.outcome === REVIEW_OUTCOMES.MISSED) {
    return `Suspicious items missed. You found ${result.found.length} of ${flagCount} suspicious parts.`;
  }

  const reasons = [];

  if (!result.correctVerdict) {
    reasons.push(
      `You marked this email as ${capitalize(verdict)}, but it is ${
        result.expectedVerdict === "scam" ? "a scam" : "safe"
      }.`,
    );
  }

  if (result.extra.length > 0) {
    reasons.push(
      `${result.extra.length} selected ${
        result.extra.length === 1 ? "part is" : "parts are"
      } not suspicious.`,
    );
  }

  if (result.missed.length > 0) {
    reasons.push(
      `${result.missed.length} suspicious ${
        result.missed.length === 1 ? "part was" : "parts were"
      } missed.`,
    );
  }

  return `Incorrect selections. ${reasons.join(" ")}`;
}

export function createEmailReview({
  confirmButton = null,
  feedback = null,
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

  function hideFeedback() {
    if (feedback) {
      feedback.hidden = true;
      feedback.textContent = "";
    }
  }

  function updateVerdictButtons() {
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

    selector?.update();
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
    updateVerdictButtons();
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
    setLocked(false);
    selector?.setEmail(scenario?.email);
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
    selector?.setEmail(scenario?.email);
    selector?.setSelectedIds(selectedPartIds);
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
    setLocked(false);
    selector?.setEmail(scenario?.email);
    updateVerdictButtons();
    hideFeedback();
  }

  function destroy() {
    scamButton?.removeEventListener("click", handleScamClick);
    safeButton?.removeEventListener("click", handleSafeClick);
    restartButton?.removeEventListener("click", restart);
    selector?.destroy();
  }

  scamButton?.addEventListener("click", handleScamClick);
  safeButton?.addEventListener("click", handleSafeClick);
  restartButton?.addEventListener("click", restart);
  updateVerdictButtons();

  return { destroy, getVerdict: () => verdict, restart, restore, setScenario };
}
