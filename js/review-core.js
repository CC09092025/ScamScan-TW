// Shared review vocabulary and scoring used by every scenario format
// (email, text messages, and websites). Keeping them here means the
// format-specific review modules only own their rendering and wording.

export const REVIEW_OUTCOMES = {
  COMPLETE: "complete",
  INCORRECT: "incorrect",
  MISSED: "missed",
};

export function evaluateReview({ parts, scenario, verdict }) {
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
