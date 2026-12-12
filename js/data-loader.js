function getScenarioType() {
  const match = window.location.pathname.match(/\/play\/([^/]+)/);

  if (!match?.[1]) {
    throw new Error("Unable to determine scenario type from the page URL.");
  }

  return match[1];
}

export async function loadScenarioData(type = getScenarioType()) {
  try {
    const url = `/api/scenarios?type=${encodeURIComponent(type)}`;
    const response = await fetch(url);

    if (!response.ok) {
      throw new Error(`HTTP ${response.status} ${response.statusText}`);
    }

    // A missing API route can come back as an HTML fallback page (HTTP 200),
    // which would otherwise fail as a cryptic JSON.parse error.
    const contentType = response.headers.get("content-type") ?? "";
    if (!contentType.includes("application/json")) {
      throw new Error(
        `Expected JSON from ${url} but received ${contentType || "an unknown content type"}. Is the API available?`,
      );
    }

    return await response.json();
  } catch (error) {
    throw new Error(`Failed to load scenario data: ${error.message}`, {
      cause: error,
    });
  }
}
