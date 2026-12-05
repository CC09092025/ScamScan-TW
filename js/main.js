import { renderScenarios } from "./renderer.js";
import { setupSearch } from "./search.js";

renderScenarios()
  .then((scenarios) => {
    setupSearch(scenarios);
  })
  .catch((error) => {
    console.error(error);
  });
