const express = require("express");
const path = require("path");
const { Pool } = require("pg");

const validateItem = require("../js/validateItem");
const app = express();

const projectRoot = path.join(__dirname, "..");
require("dotenv").config({
  path: path.join(projectRoot, ".env"),
  quiet: true,
});

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ...(process.env.DATABASE_SSL === "true"
    ? { ssl: { rejectUnauthorized: false } }
    : {}),
});

// A scenario's folder type is determined by which category-specific
// table has a row for it (scenarios.category is the topic, e.g.
// "Employment"). The text scenarios live in the "text-messages"
// category, so "text" is accepted as an alias for it.
const categoryTypes = ["email", "text-messages", "websites"];
const scenarioQueries = {
  email: {
    sql: `SELECT s.id, s.title, s.description, s.category, s.difficulty,
            s.completed, s.is_scam, s.explanation
          FROM scenarios s
          WHERE EXISTS (
            SELECT 1 FROM email_scenarios es WHERE es.scenario_id = s.id
          )
          AND ($1::text IS NULL OR LOWER(s.difficulty) = $1)
          ORDER BY s.id`,
  },
  "text-messages": {
    sql: `SELECT s.id, s.title, s.description, s.category, s.difficulty,
            s.completed, s.is_scam, s.explanation
          FROM scenarios s
          WHERE EXISTS (
            SELECT 1 FROM text_scenarios ts WHERE ts.scenario_id = s.id
          )
          AND ($1::text IS NULL OR LOWER(s.difficulty) = $1)
          ORDER BY s.id`,
  },
  websites: {
    sql: `SELECT s.id, s.title, s.description, s.category, s.difficulty,
            s.completed, s.is_scam, s.explanation
          FROM scenarios s
          WHERE EXISTS (
            SELECT 1 FROM website_scenarios ws WHERE ws.scenario_id = s.id
          )
          AND ($1::text IS NULL OR LOWER(s.difficulty) = $1)
          ORDER BY s.id`,
  },
};

// Rebuild the nested scenario shape the frontend/API has always used
// (as in the original JSON files) from the relational tables.
async function loadScenarioDetails(row, category) {
  const scenario = {};
  scenario.id = row.id;
  scenario.title = row.title;
  scenario.description = row.description;
  scenario.category = row.category;
  scenario.difficulty = row.difficulty;
  scenario.completed = row.completed;
  scenario.isScam = row.is_scam;

  if (category === "email") {
    const { rows } = await pool.query(
      `SELECT subject, sender_name AS "senderName",
              sender_address AS "senderAddress", timestamp, recipient,
              greeting, paragraphs, cta,
              signature_name AS "signatureName",
              signature_company AS "signatureCompany", attachments
       FROM email_scenarios WHERE scenario_id = $1`,
      [row.id],
    );
    scenario.email = rows[0] ?? null;
  } else if (category === "text-messages") {
    const { rows: detailRows } = await pool.query(
      `SELECT sender_name AS "senderName",
              sender_number AS "senderNumber",
              date_label AS "dateLabel"
       FROM text_scenarios WHERE scenario_id = $1`,
      [row.id],
    );
    const conversation = detailRows[0] ?? {};

    const { rows: messageRows } = await pool.query(
      `SELECT id, message_key, direction, timestamp
       FROM text_messages WHERE scenario_id = $1 ORDER BY id`,
      [row.id],
    );
    conversation.messages = [];
    for (const messageRow of messageRows) {
      const { rows: sentenceRows } = await pool.query(
        "SELECT sentence FROM text_message_sentences WHERE message_id = $1 ORDER BY sentence_order",
        [messageRow.id],
      );
      const message = {};
      message.id = messageRow.message_key;
      message.direction = messageRow.direction;
      message.timestamp = messageRow.timestamp;
      message.sentences = sentenceRows.map(
        (sentenceRow) => sentenceRow.sentence,
      );
      conversation.messages.push(message);
    }

    scenario.conversation = conversation;
  } else if (category === "websites") {
    const { rows: detailRows } = await pool.query(
      "SELECT url, page_title AS title FROM website_scenarios WHERE scenario_id = $1",
      [row.id],
    );
    const page = detailRows[0] ?? {};

    const { rows: blockRows } = await pool.query(
      `SELECT block_type, content FROM website_blocks
       WHERE scenario_id = $1 ORDER BY block_order`,
      [row.id],
    );
    page.blocks = blockRows.map((blockRow) => ({
      type: blockRow.block_type,
      ...blockRow.content,
    }));

    scenario.page = page;
  }

  const { rows: redFlagRows } = await pool.query(
    "SELECT field, reason FROM scenario_red_flags WHERE scenario_id = $1 ORDER BY id",
    [row.id],
  );
  scenario.redFlags = redFlagRows;
  scenario.explanation = row.explanation;

  const { rows: bonusRows } = await pool.query(
    "SELECT id, prompt FROM bonus_responses WHERE scenario_id = $1 ORDER BY id LIMIT 1",
    [row.id],
  );
  if (bonusRows.length > 0) {
    const { rows: optionRows } = await pool.query(
      `SELECT tier, response_text AS text, explanation
       FROM bonus_response_options WHERE bonus_response_id = $1 ORDER BY id`,
      [bonusRows[0].id],
    );
    const bonusResponses = {};
    bonusResponses.prompt = bonusRows[0].prompt;
    bonusResponses.responses = optionRows;
    scenario.bonusResponses = bonusResponses;
  }

  return scenario;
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

app.get("/api/scenarios", async (req, res) => {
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

  // Validate against the supported scenario types (and the "text"
  // alias). Arbitrary values are rejected before any query runs.
  const category = categoryTypes.includes(type)
    ? type
    : type === "text"
      ? "text-messages"
      : null;

  if (!category) {
    const message = "Requested scenario type is not supported.";
    return res.status(404).json({ error: message, message });
  }

  try {
    const { rows } = await pool.query(scenarioQueries[category].sql, [
      normalizedDifficulty ?? null,
    ]);

    const scenarios = [];
    for (const row of rows) {
      scenarios.push(await loadScenarioDetails(row, category));
    }

    return res.status(200).json(scenarios);
  } catch (error) {
    console.error(error);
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

function trimmed(value) {
  return typeof value === "string" ? value.trim() : value;
}

app.post("/api/scenarios", async (req, res) => {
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

  const body = req.body;
  const scenarioType = body.scenarioType.trim();
  const scenarioBody = body.body.trim();

  // The button arrives as { label, url } (the flat buttonLabel/
  // buttonUrl fields are also accepted by validateItem).
  const button =
    body.button &&
    typeof body.button === "object" &&
    !Array.isArray(body.button)
      ? body.button
      : null;
  const buttonLabel = trimmed(
    body.buttonLabel !== undefined
      ? body.buttonLabel
      : (button?.label ?? button?.name ?? ""),
  );
  const buttonUrl = trimmed(
    body.buttonUrl !== undefined ? body.buttonUrl : (button?.url ?? ""),
  );
  const cta =
    buttonLabel && buttonUrl ? { label: buttonLabel, url: buttonUrl } : null;

  const rawAttachments =
    body.attachments !== undefined
      ? body.attachments
      : body["attachmentName[]"] !== undefined
        ? body["attachmentName[]"]
        : body.attachmentName;
  const attachments = Array.isArray(rawAttachments)
    ? rawAttachments.map((attachment) => trimmed(attachment)).filter(Boolean)
    : typeof rawAttachments === "string" && rawAttachments.trim()
      ? [rawAttachments.trim()]
      : [];

  let client;
  try {
    client = await pool.connect();
    await client.query("BEGIN");

    const { rows } = await client.query(
      `INSERT INTO scenarios
         (title, description, category, difficulty, completed, is_scam, explanation)
       VALUES ($1, $2, $3, $4, $5, $6, $7)
       RETURNING id`,
      [
        trimmed(body.scenarioName),
        trimmed(body.description),
        scenarioType,
        body.difficulty.trim(),
        false,
        body.verdict === "scam",
        // Submissions have no explanation or red flags; the column is
        // NOT NULL, so store an empty string.
        "",
      ],
    );
    const scenarioId = rows[0].id;

    // Category-specific data. The submission form only carries the
    // fields below, so the remaining columns are left null/empty;
    // scenario types without a category table store only the shared
    // scenarios row. The submitted body becomes the main content.
    if (scenarioType === "email") {
      await client.query(
        `INSERT INTO email_scenarios (
           scenario_id, subject, sender_name, sender_address, timestamp,
           recipient, greeting, paragraphs, cta, signature_name,
           signature_company, attachments
         ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)`,
        [
          scenarioId,
          trimmed(body.scenarioName),
          trimmed(body.emailSenderName),
          trimmed(body.emailSenderAddress),
          null,
          null,
          null,
          JSON.stringify([scenarioBody]),
          cta === null ? null : JSON.stringify(cta),
          null,
          null,
          JSON.stringify(attachments),
        ],
      );
    } else if (scenarioType === "text") {
      await client.query(
        "INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label) VALUES ($1, $2, $3, $4)",
        [scenarioId, trimmed(body.scenarioName), null, null],
      );

      const { rows: messageRows } = await client.query(
        "INSERT INTO text_messages (scenario_id, message_key, direction, timestamp) VALUES ($1, $2, $3, $4) RETURNING id",
        [scenarioId, "m1", "incoming", null],
      );

      await client.query(
        "INSERT INTO text_message_sentences (message_id, sentence_order, sentence) VALUES ($1, $2, $3)",
        [messageRows[0].id, 0, scenarioBody],
      );
    } else if (scenarioType === "websites") {
      await client.query(
        "INSERT INTO website_scenarios (scenario_id, url, page_title) VALUES ($1, $2, $3)",
        [scenarioId, "", trimmed(body.scenarioName)],
      );

      await client.query(
        "INSERT INTO website_blocks (scenario_id, block_order, block_type, content) VALUES ($1, $2, $3, $4)",
        [scenarioId, 0, "text", JSON.stringify({ sentences: [scenarioBody] })],
      );
    }

    await client.query("COMMIT");

    return res.status(200).json({ ...body, id: scenarioId });
  } catch (error) {
    if (client) {
      await client.query("ROLLBACK").catch(() => {});
    }
    console.error(error);
    const message = "Failed to save scenario.";
    return res.status(500).json({ error: message, message });
  } finally {
    if (client) client.release();
  }
});

app.delete("/api/scenarios", (req, res) => {
  const message = "Scenario not found.";
  return res.status(404).json({ error: message, message });
});

app.delete("/api/scenarios/:id", async (req, res) => {
  const id = Number(req.params.id);

  if (!Number.isInteger(id)) {
    const message = "Scenario not found.";
    return res.status(404).json({ error: message, message });
  }

  try {
    // Child rows are removed by the schema's ON DELETE CASCADE.
    const { rows } = await pool.query(
      "DELETE FROM scenarios WHERE id = $1 RETURNING id",
      [id],
    );

    if (rows.length === 0) {
      const message = "Scenario not found.";
      return res.status(404).json({ error: message, message });
    }

    return res.status(200).json({ id, message: "Scenario deleted." });
  } catch (error) {
    console.error(error);
    const message = "Failed to delete scenario.";
    return res.status(500).json({ error: message, message });
  }
});

app.get("/", (req, res) => {
  res.send("Server is running.");
});

// Anything that has not matched a route above is a 404.
app.use((req, res) => {
  const message = "Not found.";
  return res.status(404).json({ error: message, message });
});

const port = process.env.PORT || 3000;

app.listen(port, () => {
  console.log(`Server listening on port ${port}`);
});
