import { renderScenarios } from "./email-renderer.js";
import { setupSearch } from "./search.js";

renderScenarios()
  .then((scenarios) => {
    if (scenarios) {
      setupSearch(scenarios);
    }
  })
  .catch((error) => {
    console.error(error);
  });
