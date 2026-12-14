const bcrypt = require("bcrypt");
const connectPgSimple = require("connect-pg-simple");
const express = require("express");
const session = require("express-session");
const path = require("path");
const { Pool } = require("pg");

const validateItem = require("../js/validateItem");
const PgSessionStore = connectPgSimple(session);
const app = express();

const projectRoot = path.join(__dirname, "..");
require("dotenv").config({
  path: path.join(projectRoot, ".env"),
  quiet: true,
});

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  // Fail requests fast (instead of hanging) while the database is
  // unreachable; the next request after it returns reconnects normally.
  connectionTimeoutMillis: 5000,
  ...(process.env.DATABASE_SSL === "true"
    ? { ssl: { rejectUnauthorized: false } }
    : {}),
});

// When the database shuts down, its idle connections in the pool error
// and the pool re-emits that as an "error" event. Without a listener,
// EventEmitter throws and crashes the server. The pool has already
// discarded the dead client by then, so logging is all that is needed;
// new connections are made on demand once the database is back.
pool.on("error", (error) => {
  console.error("Database connection error:", error);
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

// PostgreSQL-backed sessions, registered before the API routes.
const sessionSecret = process.env.SESSION_SECRET;
if (!sessionSecret) {
  console.warn(
    "SESSION_SECRET is not set; using an insecure development fallback. Set SESSION_SECRET in .env before deploying.",
  );
}
if (process.env.NODE_ENV === "production") {
  app.set("trust proxy", 1);
}
// connect-pg-simple caches its session-table creation attempt forever:
// if that first attempt fails (e.g. the server started before the
// database), every later session operation replays the same rejection
// even after the database returns. Create the table here instead,
// retrying until the database is reachable, and let the store run with
// createTableIfMissing: false so a failed query is never cached.
async function ensureSessionTable(attempt = 1) {
  try {
    await pool.query(`CREATE TABLE IF NOT EXISTS "session" (
      "sid" varchar NOT NULL COLLATE "default",
      "sess" json NOT NULL,
      "expire" timestamp(6) NOT NULL,
      CONSTRAINT "session_pkey" PRIMARY KEY ("sid")
    )`);
    await pool.query(
      'CREATE INDEX IF NOT EXISTS "IDX_session_expire" ON "session" ("expire")',
    );
  } catch (error) {
    console.warn(
      `Session table not ready (attempt ${attempt}): ${error.message}. Retrying...`,
    );
    setTimeout(
      () => ensureSessionTable(attempt + 1),
      Math.min(1000 * attempt, 10000),
    ).unref();
  }
}
ensureSessionTable();

app.use(
  session({
    cookie: {
      httpOnly: true,
      maxAge: 1000 * 60 * 60 * 24 * 7,
      sameSite: "lax",
      secure: process.env.NODE_ENV === "production",
    },
    resave: false,
    saveUninitialized: false,
    secret: sessionSecret || "dev-only-insecure-secret",
    store: new PgSessionStore({
      createTableIfMissing: false,
      pool,
      tableName: "session",
    }),
  }),
);

// Public account fields: never expose password_hash.
function publicAccount(row) {
  const account = {};
  account.id = row.id;
  account.username = row.username;
  account.email = row.email;
  account.can_submit = row.can_submit;
  account.created_at = row.created_at;
  account.last_login = row.last_login;
  return account;
}

// Resolve the signed-in account from the session. Returns null (after
// sending the response) when there is no usable account, so callers can
// simply return. The account id always comes from the session; clients
// never supply it. The account row is loaded here so every account-scoped
// route shares one definition of "signed in" — including the case where a
// cookie outlives the account it points at.
async function requireAccount(req, res) {
  const accountId = req.session?.userId;

  if (!accountId) {
    const message = "Not authenticated.";
    res.status(401).json({ error: message, message });
    return null;
  }

  try {
    const { rows } = await pool.query(
      `SELECT id, username, email, can_submit, created_at, last_login
       FROM accounts WHERE id = $1`,
      [accountId],
    );

    if (rows.length === 0) {
      const message = "Not authenticated.";
      res.status(401).json({ error: message, message });
      return null;
    }

    return rows[0];
  } catch (error) {
    console.error(error);
    const message = "Failed to load account.";
    res.status(500).json({ error: message, message });
    return null;
  }
}

app.post("/api/accounts", async (req, res) => {
  const body = req.body || {};
  const username =
    typeof body.username === "string" ? body.username.trim() : "";
  const email =
    typeof body.email === "string" ? body.email.trim().toLowerCase() : "";
  const password = body.password;

  if (!username) {
    const message = "Username is required.";
    return res.status(400).json({ error: message, message });
  }
  if (!/^[A-Za-z0-9_.-]{3,50}$/.test(username)) {
    const message =
      "Username must be 3-50 characters and contain only letters, numbers, underscores, hyphens, or dots.";
    return res.status(400).json({ error: message, message });
  }
  if (!email) {
    const message = "Email is required.";
    return res.status(400).json({ error: message, message });
  }
  if (email.length > 255 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    const message = "Enter a valid email address.";
    return res.status(400).json({ error: message, message });
  }
  if (typeof password !== "string" || password.length === 0) {
    const message = "Password is required.";
    return res.status(400).json({ error: message, message });
  }
  if (password.length < 8) {
    const message = "Password must be at least 8 characters long.";
    return res.status(400).json({ error: message, message });
  }

  try {
    const passwordHash = await bcrypt.hash(password, 10);
    const { rows } = await pool.query(
      `INSERT INTO accounts (username, email, password_hash)
       VALUES ($1, $2, $3)
       RETURNING id, username, email, can_submit, created_at, last_login`,
      [username, email, passwordHash],
    );

    return res.status(201).json(publicAccount(rows[0]));
  } catch (error) {
    if (error.code === "23505") {
      const message =
        error.constraint === "accounts_email_key"
          ? "Email is already registered."
          : error.constraint === "accounts_username_key"
            ? "Username is already registered."
            : "Username or email is already registered.";
      return res.status(409).json({ error: message, message });
    }

    console.error(error);
    const message = "Failed to register account.";
    return res.status(500).json({ error: message, message });
  }
});

app.post("/api/auth/login", async (req, res) => {
  const body = req.body || {};
  const email =
    typeof body.email === "string" ? body.email.trim().toLowerCase() : "";
  const password = body.password;

  if (!email) {
    const message = "Email is required.";
    return res.status(400).json({ error: message, message });
  }
  if (typeof password !== "string" || password.length === 0) {
    const message = "Password is required.";
    return res.status(400).json({ error: message, message });
  }

  try {
    const { rows } = await pool.query(
      `SELECT id, username, email, password_hash, can_submit,
              created_at, last_login
       FROM accounts WHERE email = $1`,
      [email],
    );
    const account = rows[0];
    const passwordValid = account
      ? await bcrypt.compare(password, account.password_hash)
      : false;

    if (!account || !passwordValid) {
      const message = "Invalid email or password.";
      return res.status(401).json({ error: message, message });
    }

    const { rows: updatedRows } = await pool.query(
      `UPDATE accounts SET last_login = CURRENT_TIMESTAMP
       WHERE id = $1 RETURNING id, username, email, can_submit, created_at, last_login`,
      [account.id],
    );

    req.session.regenerate((regenerateError) => {
      if (regenerateError) {
        console.error(regenerateError);
        const message = "Failed to log in.";
        return res.status(500).json({ error: message, message });
      }

      req.session.userId = updatedRows[0].id;
      return req.session.save((saveError) => {
        if (saveError) {
          console.error(saveError);
          const message = "Failed to log in.";
          return res.status(500).json({ error: message, message });
        }

        return res.status(200).json(publicAccount(updatedRows[0]));
      });
    });
  } catch (error) {
    console.error(error);
    const message = "Failed to log in.";
    return res.status(500).json({ error: message, message });
  }
});

app.post("/api/auth/logout", (req, res) => {
  if (!req.session) {
    return res.status(200).json({ message: "Logged out successfully." });
  }

  return req.session.destroy((error) => {
    if (error) {
      console.error(error);
      const message = "Failed to log out.";
      return res.status(500).json({ error: message, message });
    }

    res.clearCookie("connect.sid", {
      httpOnly: true,
      path: "/",
      sameSite: "lax",
      secure: process.env.NODE_ENV === "production",
    });
    return res.status(200).json({ message: "Logged out successfully." });
  });
});

app.get("/api/auth/me", async (req, res) => {
  const account = await requireAccount(req, res);

  if (!account) {
    return;
  }

  return res.status(200).json(publicAccount(account));
});

// Scenario results for the signed-in account. Both routes scope every
// query by the session's account id, so a result can only be written
// to or read from the caller's own account.

app.delete("/api/scenario-results", async (req, res) => {
  const account = await requireAccount(req, res);

  if (!account) {
    return;
  }

  const rawScenarioId = req.query.scenarioId;
  const scenarioId = Number(rawScenarioId);

  if (!Number.isInteger(scenarioId) || scenarioId <= 0) {
    const message = "Invalid scenario id.";
    return res.status(400).json({ error: message, message });
  }

  try {
    await pool.query(
      `DELETE FROM account_scenario_results
       WHERE account_id = $1 AND scenario_id = $2`,
      [account.id, scenarioId],
    );

    return res.status(200).json({ message: "Scenario result cleared.", scenarioId });
  } catch (error) {
    console.error(error);
    const message = "Failed to clear scenario result.";
    return res.status(500).json({ error: message, message });
  }
});
app.get("/api/scenario-results", async (req, res) => {
  const account = await requireAccount(req, res);

  if (!account) {
    return;
  }

  // Optional filter for a single scenario.
  const rawScenarioId = req.query.scenarioId;
  let scenarioId = null;

  if (rawScenarioId !== undefined) {
    scenarioId = Number(rawScenarioId);

    if (!Number.isInteger(scenarioId) || scenarioId <= 0) {
      const message = "Invalid scenario id.";
      return res.status(400).json({ error: message, message });
    }
  }

  try {
    const { rows } = await pool.query(
      `SELECT scenario_id AS "scenarioId", outcome, details,
              completed_at AS "completedAt"
       FROM account_scenario_results
       WHERE account_id = $1
         AND ($2::integer IS NULL OR scenario_id = $2)
       ORDER BY completed_at DESC, id DESC`,
      [account.id, scenarioId],
    );

    return res.status(200).json(rows);
  } catch (error) {
    console.error(error);
    const message = "Failed to load scenario results.";
    return res.status(500).json({ error: message, message });
  }
});

function normalizeResultDetails(value) {
  const source =
    value && typeof value === "object" && !Array.isArray(value) ? value : {};

  const verdict =
    source.verdict === "scam" || source.verdict === "safe"
      ? source.verdict
      : null;

  const selectedPartIds = Array.isArray(source.selectedPartIds)
    ? source.selectedPartIds
        .filter((id) => typeof id === "string" && id.length > 0)
        .slice(0, 200)
    : [];

  const bonusResponseTier =
    typeof source.bonusResponseTier === "string" &&
    source.bonusResponseTier.length > 0
      ? source.bonusResponseTier.slice(0, 50)
      : null;

  const details = { selectedPartIds, verdict };
  if (bonusResponseTier) {
    details.bonusResponseTier = bonusResponseTier;
  }
  return details;
}

app.post("/api/scenario-results", async (req, res) => {
  const account = await requireAccount(req, res);

  if (!account) {
    return;
  }

  const body = req.body || {};
  const rawScenarioId = body.scenarioId;
  const scenarioId =
    typeof rawScenarioId === "number" || typeof rawScenarioId === "string"
      ? Number(rawScenarioId)
      : NaN;
  const outcome = body.outcome;
  const allowedOutcomes = new Set(["complete", "incorrect", "missed"]);
  const details = normalizeResultDetails(body.details);

  if (!Number.isInteger(scenarioId) || scenarioId <= 0) {
    const message = "Invalid scenario id.";
    return res.status(400).json({ error: message, message });
  }
  if (typeof outcome !== "string" || !allowedOutcomes.has(outcome)) {
    const message = "Outcome must be complete, incorrect, or missed.";
    return res.status(400).json({ error: message, message });
  }

  try {
    // One row per account/scenario: replaying a scenario replaces the
    // previous result instead of failing on the UNIQUE constraint.
    const { rows } = await pool.query(
      `INSERT INTO account_scenario_results (account_id, scenario_id, outcome, details)
       VALUES ($1, $2, $3, $4::jsonb)
       ON CONFLICT (account_id, scenario_id)
       DO UPDATE SET outcome = EXCLUDED.outcome,
                     details = EXCLUDED.details,
                     completed_at = CURRENT_TIMESTAMP
       RETURNING scenario_id AS "scenarioId", outcome, details,
                 completed_at AS "completedAt"`,
      [account.id, scenarioId, outcome, JSON.stringify(details)],
    );

    return res.status(201).json(rows[0]);
  } catch (error) {
    if (error.code === "23503") {
      // requireAccount already ruled this out, but the account can be
      // deleted between that check and this insert.
      if (error.constraint === "account_scenario_results_account_id_fkey") {
        const message = "Not authenticated.";
        return res.status(401).json({ error: message, message });
      }

      const message = "Scenario not found.";
      return res.status(404).json({ error: message, message });
    }

    console.error(error);
    const message = "Failed to save scenario result.";
    return res.status(500).json({ error: message, message });
  }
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

app.get("/api/submissions", async (req, res) => {
  const account = await requireAccount(req, res);

  if (!account) {
    return;
  }

  try {
    const { rows } = await pool.query(
      `SELECT id, name, type, description, body, predicted_difficulty AS "predictedDifficulty",
              is_scam AS "isScam", submitted_at AS "submittedAt", status, specific_data AS "specificData"
       FROM submissions
       WHERE account_id = $1
       ORDER BY submitted_at DESC, id DESC`,
      [account.id],
    );

    return res.status(200).json(rows);
  } catch (error) {
    console.error(error);
    const message = "Failed to load submissions.";
    return res.status(500).json({ error: message, message });
  }
});

app.get("/api/submissions/:id", async (req, res) => {
  const account = await requireAccount(req, res);

  if (!account) {
    return;
  }

  const id = Number(req.params.id);
  if (!Number.isInteger(id) || id <= 0) {
    const message = "Submission not found.";
    return res.status(404).json({ error: message, message });
  }

  try {
    const { rows } = await pool.query(
      `SELECT id, name, type, description, body, predicted_difficulty AS "predictedDifficulty",
              is_scam AS "isScam", submitted_at AS "submittedAt", status, specific_data AS "specificData"
       FROM submissions
       WHERE id = $1 AND account_id = $2`,
      [id, account.id],
    );

    if (rows.length === 0) {
      const message = "Submission not found.";
      return res.status(404).json({ error: message, message });
    }

    return res.status(200).json(rows[0]);
  } catch (error) {
    console.error(error);
    const message = "Failed to load submission.";
    return res.status(500).json({ error: message, message });
  }
});

app.put("/api/submissions/:id", async (req, res) => {
  const account = await requireAccount(req, res);

  if (!account) {
    return;
  }

  if (account.can_submit !== true) {
    const message = "This account is not allowed to submit scenarios.";
    return res.status(403).json({ error: message, message });
  }

  const id = Number(req.params.id);
  if (!Number.isInteger(id) || id <= 0) {
    const message = "Submission not found.";
    return res.status(404).json({ error: message, message });
  }

  const normalized = normalizeSubmission(req.body);
  if (normalized.error) {
    return res.status(normalized.status).json(normalized.error);
  }

  const data = normalized.data;

  try {
    const { rows } = await pool.query(
      `UPDATE submissions
       SET name = $1, type = $2, description = $3, body = $4,
           predicted_difficulty = $5, is_scam = $6, specific_data = $7
       WHERE id = $8 AND account_id = $9 AND status = 'pending'
       RETURNING id, account_id, name, type, description, body, predicted_difficulty,
         is_scam, submitted_at, status, specific_data`,
      [
        data.name,
        data.type,
        data.description,
        data.body,
        data.difficulty,
        data.isScam,
        JSON.stringify(data.specificData),
        id,
        account.id,
      ],
    );

    if (rows.length === 0) {
      const message = "Submission not found or can no longer be edited.";
      return res.status(404).json({ error: message, message });
    }

    return res.status(200).json(rows[0]);
  } catch (error) {
    console.error(error);
    const message = "Failed to update submission.";
    return res.status(500).json({ error: message, message });
  }
});

app.delete("/api/submissions/:id", async (req, res) => {
  const account = await requireAccount(req, res);

  if (!account) {
    return;
  }

  const id = Number(req.params.id);
  if (!Number.isInteger(id) || id <= 0) {
    const message = "Submission not found.";
    return res.status(404).json({ error: message, message });
  }

  try {
    const { rows } = await pool.query(
      `DELETE FROM submissions
       WHERE id = $1 AND account_id = $2
       RETURNING id`,
      [id, account.id],
    );

    if (rows.length === 0) {
      const message = "Submission not found.";
      return res.status(404).json({ error: message, message });
    }

    return res.status(200).json({ id, message: "Submission deleted." });
  } catch (error) {
    console.error(error);
    const message = "Failed to delete submission.";
    return res.status(500).json({ error: message, message });
  }
});

function normalizeSubmission(body) {
  const validationError = validateItem(body);

  if (validationError) {
    if (validationError === "This field is required.") {
      const missing = firstMissingField(body);
      if (missing) {
        const message = `${missing.label} (${missing.name}): This field is required.`;
        return { error: { error: message, field: missing.name, message }, status: 400 };
      }
    }

    return { error: { error: validationError, message: validationError }, status: 400 };
  }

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

  // Category-specific data stored in specific_data. Only email
  // submissions carry extra fields; the form has no text- or
  // website-specific fields beyond the shared submission columns.
  const specificData = {};
  if (scenarioType === "email") {
    const replyToAddress = trimmed(body.emailReplyToAddress);
    specificData.senderName = trimmed(body.emailSenderName);
    specificData.senderAddress = trimmed(body.emailSenderAddress);
    specificData.replyToAddress = replyToAddress ? replyToAddress : null;
    specificData.attachments = attachments;
    specificData.button = cta;
  }

  return {
    data: {
      body: scenarioBody,
      description: trimmed(body.description),
      difficulty: trimmed(body.difficulty),
      isScam: body.verdict === "scam",
      name: trimmed(body.scenarioName),
      specificData,
      type: scenarioType,
    },
  };
}

app.post("/api/submissions", async (req, res) => {
  const account = await requireAccount(req, res);

  if (!account) {
    return;
  }

  if (account.can_submit !== true) {
    const message = "This account is not allowed to submit scenarios.";
    return res.status(403).json({ error: message, message });
  }

  const normalized = normalizeSubmission(req.body);
  if (normalized.error) {
    return res.status(normalized.status).json(normalized.error);
  }

  const data = normalized.data;

  try {
    const { rows } = await pool.query(
      `INSERT INTO submissions
         (account_id, name, type, description, body, predicted_difficulty, is_scam, specific_data)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
       RETURNING id, account_id, name, type, description, body, predicted_difficulty,
         is_scam, submitted_at, status, specific_data`,
      [
        account.id,
        data.name,
        data.type,
        data.description,
        data.body,
        data.difficulty,
        data.isScam,
        JSON.stringify(data.specificData),
      ],
    );

    return res.status(201).json(rows[0]);
  } catch (error) {
    console.error(error);
    const message = "Failed to save scenario.";
    return res.status(500).json({ error: message, message });
  }
});

app.get("/", (req, res) => {
  res.send("Server is running.");
});

// Errors forwarded here (e.g. by the session store while the database
// is unreachable) get a JSON response instead of Express's HTML page,
// so API clients see a normal failure and the next request can succeed
// once the database is back.
app.use((err, req, res, next) => {
  console.error(err);
  if (res.headersSent) {
    return next(err);
  }
  const message = "Internal server error.";
  return res.status(500).json({ error: message, message });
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
