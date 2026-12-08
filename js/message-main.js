import { renderMessageScenarios } from "./message-renderer.js";
import { setupSearch } from "./search.js";

renderMessageScenarios()
  .then((scenarios) => {
    if (scenarios) {
      setupSearch(scenarios);
    }
  })
  .catch((error) => {
    console.error(error);
  });
