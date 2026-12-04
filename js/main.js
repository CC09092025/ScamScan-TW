import { loadScenarioData } from "./data-loader.js";

async function init() {
  try {
    const data = await loadScenarioData();

    console.log("Scenario data loaded:", data);
    console.log("Number of scenarios:", data.length);
  } catch (error) {
    console.error(error);
  }
}

init();
