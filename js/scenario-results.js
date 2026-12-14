import { REVIEW_OUTCOMES } from "./review-core.js";

const OUTCOMES = new Set(Object.values(REVIEW_OUTCOMES));

function normalizeDetails(value) {
  const source =
    value && typeof value === "object" && !Array.isArray(value) ? value : {};

  const verdict =
    source.verdict === "scam" || source.verdict === "safe"
      ? source.verdict
      : null;
  const selectedPartIds = Array.isArray(source.selectedPartIds)
    ? source.selectedPartIds.filter((id) => typeof id === "string" && id)
    : [];
  const bonusResponseTier =
    typeof source.bonusResponseTier === "string" && source.bonusResponseTier
      ? source.bonusResponseTier
      : null;

  return { bonusResponseTier, selectedPartIds, verdict };
}

// Persist a finished scenario for the signed-in account. The account
// is taken from the session on the server, so only the scenario id,
// outcome, and the user's selections are sent.
//
// Saving is best-effort: anonymous visitors simply get a 401 (their
// result is not stored) and any other failure is swallowed so play is
// never interrupted.
export async function clearScenarioResult(scenarioId) {
  if (!Number.isInteger(scenarioId)) {
    return;
  }

  try {
    await fetch(
      `/api/scenario-results?scenarioId=${encodeURIComponent(scenarioId)}`,
      {
        method: "DELETE",
      },
    );
  } catch (error) {
    console.debug("Scenario result was not cleared:", error);
  }
}

export async function saveScenarioResult(scenarioId, outcome, details = {}) {
  if (!Number.isInteger(scenarioId) || !OUTCOMES.has(outcome)) {
    return;
  }

  try {
    await fetch("/api/scenario-results", {
      body: JSON.stringify({
        details: normalizeDetails(details),
        outcome,
        scenarioId,
      }),
      headers: { "Content-Type": "application/json" },
      method: "POST",
    });
  } catch (error) {
    console.debug("Scenario result was not saved:", error);
  }
}

// Load the signed-in account's saved results. Anonymous visitors get a
// 401, which we treat as "no saved results" so play works the same as
// before.
export async function loadSavedScenarioResults() {
  try {
    const response = await fetch("/api/scenario-results");

    if (!response.ok) {
      return new Map();
    }

    const data = await response.json();
    const results = new Map();

    for (const row of Array.isArray(data) ? data : []) {
      const scenarioId = Number(row?.scenarioId);
      const outcome = row?.outcome;

      if (!Number.isInteger(scenarioId) || !OUTCOMES.has(outcome)) {
        continue;
      }

      results.set(scenarioId, {
        details: normalizeDetails(row.details),
        outcome,
      });
    }

    return results;
  } catch (error) {
    console.debug("Saved scenario results were not loaded:", error);
    return new Map();
  }
}
