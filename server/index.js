const express = require("express");
const fs = require("fs");
const path = require("path");

const validateItem = require("../js/validateItem");
const app = express();

const projectRoot = path.join(__dirname, "..");
const scenariosDir = path.join(projectRoot, "public", "scenarios");

// Temporary in-memory storage for submitted scenarios, until PostgreSQL
const submittedScenarios = [];
let nextId = 1;

// The text scenarios live in the "text-messages" folder; accept the
// shorter "text" name as an alias for it.
const categoryAliases = {
  text: "text-messages",
};

function listCategories() {
  return fs
    .readdirSync(scenariosDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .sort();
}

function loadScenarios(category) {
  const filePath = path.join(scenariosDir, category, "data.json");
  const data = JSON.parse(fs.readFileSync(filePath, "utf8"));

  if (!Array.isArray(data)) {
    throw new Error(`Expected an array in ${filePath}`);
  }

  return data;
}

app.use((req, res, next) => {
  res.on("finish", () => {
    console.log(`${req.method} ${req.originalUrl} ${res.statusCode}`);
  });
  next();
});

// Serve the Vite build output.
app.use(express.static(path.join(projectRoot, "dist")));
app.use(express.json());

// Return a JSON 400 (rather than Express's default HTML error page)
// when the request body is not valid JSON.
app.use((err, req, res, next) => {
  if (err && err.type === "entity.parse.failed") {
    const message = "Invalid JSON in request body.";
    return res.status(400).json({ error: message, message });
  }
  return next(err);
});

app.get("/api/scenarios", (req, res) => {
  const type = req.query.type;

  if (typeof type !== "string" || !type.trim()) {
    const message = "A type query parameter is required.";
    return res.status(400).json({ error: message, message });
  }

  // Optional difficulty filter.
  // ("Easy", "Medium", "Hard")
  const difficulty = req.query.difficulty;
  let normalizedDifficulty;
  if (difficulty !== undefined) {
    normalizedDifficulty =
      typeof difficulty === "string" ? difficulty.trim().toLowerCase() : null;

    if (!["easy", "hard", "medium"].includes(normalizedDifficulty)) {
      const message = "Invalid difficulty. Must be easy, medium, or hard.";
      return res.status(400).json({ error: message, message });
    }
  }

  let categories;
  try {
    categories = listCategories();
  } catch {
    const message = "Failed to load scenarios.";
    return res.status(500).json({ error: message, message });
  }

  // Validate against the actual category folders so arbitrary paths
  // and directory traversal (e.g. "../server") are rejected.
  const category = categories.includes(type)
    ? type
    : categories.includes(categoryAliases[type])
      ? categoryAliases[type]
      : null;

  if (!category) {
    const message = "Requested scenario type is not supported.";
    return res.status(404).json({ error: message, message });
  }

  try {
    const scenarios = loadScenarios(category);
    const filtered = normalizedDifficulty
      ? scenarios.filter(
          (scenario) =>
            typeof scenario.difficulty === "string" &&
            scenario.difficulty.toLowerCase() === normalizedDifficulty,
        )
      : scenarios;

    return res.status(200).json(filtered);
  } catch {
    const message = "Failed to load scenarios.";
    return res.status(500).json({ error: message, message });
  }
});

const requiredFields = [
  { label: "Scenario name", name: "scenarioName" },
  { label: "Scenario type", name: "scenarioType" },
  { label: "Description", name: "description" },
  { label: "Scenario body", name: "body" },
];
const emailRequiredFields = [
  { label: "Sender name", name: "emailSenderName" },
  { label: "Sender address", name: "emailSenderAddress" },
];

function firstMissingField(body) {
  const isEmail =
    typeof body?.scenarioType === "string" &&
    body.scenarioType.trim() === "email";
  const fields = isEmail
    ? [...requiredFields, ...emailRequiredFields]
    : requiredFields;

  return fields.find(
    (field) =>
      typeof body?.[field.name] !== "string" || !body[field.name].trim(),
  );
}

app.post("/api/scenarios", (req, res) => {
  const validationError = validateItem(req.body);

  if (validationError) {
    if (validationError === "This field is required.") {
      const missing = firstMissingField(req.body);
      if (missing) {
        const message = `${missing.label} (${missing.name}): This field is required.`;
        return res
          .status(400)
          .json({ error: message, field: missing.name, message });
      }
    }

    return res
      .status(400)
      .json({ error: validationError, message: validationError });
  }

  const scenario = { ...req.body, id: nextId++ };
  submittedScenarios.push(scenario);

  return res.status(200).json(scenario);
});

app.delete("/api/scenarios", (req, res) => {
  const message = "Scenario not found.";
  return res.status(404).json({ error: message, message });
});

app.delete("/api/scenarios/:id", (req, res) => {
  const id = Number(req.params.id);
  const index = Number.isInteger(id)
    ? submittedScenarios.findIndex((scenario) => scenario.id === id)
    : -1;

  if (index === -1) {
    const message = "Scenario not found.";
    return res.status(404).json({ error: message, message });
  }

  submittedScenarios.splice(index, 1);

  return res.status(200).json({ id, message: "Scenario deleted." });
});

app.get("/", (req, res) => {
  res.send("Server is running.");
});

// Anything that has not matched a route above is a 404.
app.use((req, res) => {
  const message = "Not found.";
  return res.status(404).json({ error: message, message });
});

app.listen(5000, () => {
  console.log("Server listening on port 5000");
});
