function getScenarioType() {
  const match = window.location.pathname.match(/\/play\/([^/]+)/);

  if (!match?.[1]) {
    throw new Error("Unable to determine scenario type from the page URL.");
  }

  return match[1];
}

export async function loadScenarioData(type = getScenarioType()) {
  try {
    const response = await fetch(`/scenarios/${type}/data.json`);

    if (!response.ok) {
      throw new Error(`HTTP ${response.status} ${response.statusText}`);
    }

    return await response.json();
  } catch (error) {
    throw new Error(`Failed to load scenario data: ${error.message}`, {
      cause: error,
    });
  }
}
