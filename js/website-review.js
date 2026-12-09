import { evaluateEmailReview, REVIEW_OUTCOMES } from "./email-review.js";
import { createEmailPartSelector } from "./email-selector.js";

function capitalize(value) {
  return value.charAt(0).toUpperCase() + value.slice(1);
}

function buildReviewMessage(result, verdict) {
  const flagCount = result.flags.size;

  if (result.outcome === REVIEW_OUTCOMES.COMPLETE) {
    return flagCount === 0
      ? "Completed successfully. You correctly marked this website as safe."
      : `Completed successfully. You found all ${flagCount} suspicious items.`;
  }

  if (result.outcome === REVIEW_OUTCOMES.MISSED) {
    return `Suspicious items missed. You found ${result.found.length} of ${flagCount} suspicious items.`;
  }

  const reasons = [];

  if (!result.correctVerdict) {
    reasons.push(
      `You marked this website as ${capitalize(verdict)}, but it is ${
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

export function createWebsiteReview({
  confirmButton = null,
  feedback = null,
  onResult = null,
  root,
  safeButton = null,
  scamButton = null,
  selectionControls = null,
} = {}) {
  let scenario = null;
  let verdict = null;

  function hideFeedback() {
    if (feedback) {
      feedback.hidden = true;
      feedback.textContent = "";
    }
  }

  function updateVerdictButtons() {
    scamButton?.setAttribute("aria-pressed", String(verdict === "scam"));
    safeButton?.setAttribute("aria-pressed", String(verdict === "safe"));
    selector?.update();
  }

  function handleConfirm(parts) {
    if (!scenario || !verdict) {
      return;
    }

    const result = evaluateEmailReview({ parts, scenario, verdict });
    const message = buildReviewMessage(result, verdict);

    if (feedback) {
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

  function setScenario(nextScenario) {
    scenario = nextScenario ?? null;
    verdict = null;
    selector?.setEmail(scenario?.page);
    updateVerdictButtons();
    hideFeedback();
  }

  function destroy() {
    scamButton?.removeEventListener("click", handleScamClick);
    safeButton?.removeEventListener("click", handleSafeClick);
    selector?.destroy();
  }

  scamButton?.addEventListener("click", handleScamClick);
  safeButton?.addEventListener("click", handleSafeClick);
  updateVerdictButtons();

  return { destroy, getVerdict: () => verdict, setScenario };
}
