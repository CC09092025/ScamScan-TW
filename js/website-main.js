import { setupSearch } from "./search.js";
import { renderWebsiteScenarios } from "./website-renderer.js";

renderWebsiteScenarios()
  .then((scenarios) => {
    if (scenarios) {
      setupSearch(scenarios);
    }
  })
  .catch((error) => {
    console.error(error);
  });
