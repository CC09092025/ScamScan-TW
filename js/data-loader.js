export async function loadScenarioData() {
  try {
    const response = await fetch("./data.json");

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
