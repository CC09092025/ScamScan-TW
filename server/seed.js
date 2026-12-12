const fs = require("fs");
const path = require("path");
const { Pool } = require("pg");

const projectRoot = path.join(__dirname, "..");
const scenariosDir = path.join(projectRoot, "public", "scenarios");

// Load DATABASE_URL (and optionally DATABASE_SSL) from the project .env.
// Node >= 20.12 provides process.loadEnvFile, so dotenv is not needed.
const envPath = path.join(projectRoot, ".env");
if (fs.existsSync(envPath) && typeof process.loadEnvFile === "function") {
  process.loadEnvFile(envPath);
}

const reset = process.argv.includes("--reset");

// Category folders under public/scenarios/, in alphabetical order.
function listCategories() {
  return fs
    .readdirSync(scenariosDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .sort();
}

function loadCategoryScenarios(category) {
  const filePath = path.join(scenariosDir, category, "data.json");
  const data = JSON.parse(fs.readFileSync(filePath, "utf8"));

  if (!Array.isArray(data)) {
    throw new Error(`Expected an array of scenarios in ${filePath}`);
  }

  return data;
}

function requireObject(value, description) {
  if (!value || typeof value !== "object" || Array.isArray(value)) {
    throw new Error(`Unsupported scenario structure: missing ${description}`);
  }
  return value;
}

async function insertRedFlags(client, scenarioId, scenario) {
  if (scenario.redFlags === undefined) return;
  if (!Array.isArray(scenario.redFlags)) {
    throw new Error(
      `Unsupported scenario structure: redFlags for "${scenario.title}" is not an array`,
    );
  }

  for (const redFlag of scenario.redFlags) {
    await client.query(
      "INSERT INTO scenario_red_flags (scenario_id, field, reason) VALUES ($1, $2, $3)",
      [scenarioId, redFlag.field, redFlag.reason],
    );
  }
}

async function insertBonusResponses(client, scenarioId, scenario) {
  if (scenario.bonusResponses === undefined) return;

  const bonus = requireObject(
    scenario.bonusResponses,
    `bonusResponses for "${scenario.title}"`,
  );
  if (!Array.isArray(bonus.responses)) {
    throw new Error(
      `Unsupported scenario structure: bonusResponses.responses for "${scenario.title}" is not an array`,
    );
  }

  const { rows } = await client.query(
    "INSERT INTO bonus_responses (scenario_id, prompt) VALUES ($1, $2) RETURNING id",
    [scenarioId, bonus.prompt],
  );
  const bonusResponseId = rows[0].id;

  for (const option of bonus.responses) {
    await client.query(
      "INSERT INTO bonus_response_options (bonus_response_id, tier, response_text, explanation) VALUES ($1, $2, $3, $4)",
      [bonusResponseId, option.tier, option.text, option.explanation],
    );
  }
}

async function insertEmail(client, scenarioId, scenario) {
  const email = requireObject(
    scenario.email,
    `email data for "${scenario.title}"`,
  );

  await client.query(
    `INSERT INTO email_scenarios (
       scenario_id, subject, sender_name, sender_address, timestamp,
       recipient, greeting, paragraphs, cta, signature_name,
       signature_company, attachments
     ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)`,
    [
      scenarioId,
      email.subject,
      email.senderName,
      email.senderAddress,
      email.timestamp ?? null,
      email.recipient ?? null,
      email.greeting ?? null,
      JSON.stringify(email.paragraphs ?? []),
      email.cta == null ? null : JSON.stringify(email.cta),
      email.signatureName ?? null,
      email.signatureCompany ?? null,
      JSON.stringify(email.attachments ?? []),
    ],
  );
}

async function insertTextMessages(client, scenarioId, scenario) {
  const conversation = requireObject(
    scenario.conversation,
    `conversation data for "${scenario.title}"`,
  );

  await client.query(
    "INSERT INTO text_scenarios (scenario_id, sender_name, sender_number, date_label) VALUES ($1, $2, $3, $4)",
    [
      scenarioId,
      conversation.senderName,
      conversation.senderNumber ?? null,
      conversation.dateLabel ?? null,
    ],
  );

  if (!Array.isArray(conversation.messages)) {
    throw new Error(
      `Unsupported scenario structure: conversation.messages for "${scenario.title}" is not an array`,
    );
  }

  for (const message of conversation.messages) {
    if (!Array.isArray(message.sentences)) {
      throw new Error(
        `Unsupported scenario structure: sentences for message "${message.id}" in "${scenario.title}" is not an array`,
      );
    }

    const { rows } = await client.query(
      "INSERT INTO text_messages (scenario_id, message_key, direction, timestamp) VALUES ($1, $2, $3, $4) RETURNING id",
      [scenarioId, message.id, message.direction, message.timestamp ?? null],
    );
    const messageId = rows[0].id;

    for (let index = 0; index < message.sentences.length; index++) {
      await client.query(
        "INSERT INTO text_message_sentences (message_id, sentence_order, sentence) VALUES ($1, $2, $3)",
        [messageId, index, message.sentences[index]],
      );
    }
  }
}

async function insertWebsite(client, scenarioId, scenario) {
  const page = requireObject(
    scenario.page,
    `page data for "${scenario.title}"`,
  );

  await client.query(
    "INSERT INTO website_scenarios (scenario_id, url, page_title) VALUES ($1, $2, $3)",
    [scenarioId, page.url, page.title],
  );

  if (!Array.isArray(page.blocks)) {
    throw new Error(
      `Unsupported scenario structure: page.blocks for "${scenario.title}" is not an array`,
    );
  }

  for (let index = 0; index < page.blocks.length; index++) {
    const block = page.blocks[index];
    if (!block || typeof block.type !== "string") {
      throw new Error(
        `Unsupported scenario structure: block ${index} in "${scenario.title}" has no type`,
      );
    }

    const { type: blockType, ...content } = block;

    await client.query(
      "INSERT INTO website_blocks (scenario_id, block_order, block_type, content) VALUES ($1, $2, $3, $4)",
      [scenarioId, index, blockType, JSON.stringify(content)],
    );
  }
}

const categoryInserters = {
  email: insertEmail,
  "text-messages": insertTextMessages,
  websites: insertWebsite,
};

async function seedScenario(client, category, scenario) {
  const insertCategoryData = categoryInserters[category];
  if (!insertCategoryData) {
    throw new Error(
      `Unsupported category "${category}": no seeder for "${scenario.title}"`,
    );
  }

  const { rows } = await client.query(
    `INSERT INTO scenarios
       (title, description, category, difficulty, completed, is_scam, explanation)
     VALUES ($1, $2, $3, $4, $5, $6, $7)
     RETURNING id`,
    [
      scenario.title,
      scenario.description,
      scenario.category,
      scenario.difficulty,
      scenario.completed ?? false,
      scenario.isScam,
      scenario.explanation,
    ],
  );
  const scenarioId = rows[0].id;

  await insertCategoryData(client, scenarioId, scenario);
  await insertRedFlags(client, scenarioId, scenario);
  await insertBonusResponses(client, scenarioId, scenario);
}

async function main() {
  if (!process.env.DATABASE_URL) {
    console.error(
      "DATABASE_URL is not set. Add it to the environment or the project .env file.",
    );
    process.exitCode = 1;
    return;
  }

  // Read and parse every category up front so a missing or invalid
  // file (or an unsupported category) fails before touching the DB.
  const categories = listCategories().map((category) => {
    if (!categoryInserters[category]) {
      throw new Error(
        `Unsupported category "${category}": no seeder is implemented for public/scenarios/${category}`,
      );
    }
    return { category, scenarios: loadCategoryScenarios(category) };
  });

  const pool = new Pool({
    connectionString: process.env.DATABASE_URL,
    ...(process.env.DATABASE_SSL === "true"
      ? { ssl: { rejectUnauthorized: false } }
      : {}),
  });

  let client;
  try {
    client = await pool.connect();
    await client.query("BEGIN");

    if (reset) {
      await client.query(
        `TRUNCATE scenarios, email_scenarios, text_scenarios, text_messages,
           text_message_sentences, scenario_red_flags, bonus_responses,
           bonus_response_options, website_scenarios, website_blocks
         RESTART IDENTITY CASCADE`,
      );
    } else {
      const { rows } = await client.query(
        "SELECT COUNT(*)::int AS count FROM scenarios",
      );
      if (rows[0].count > 0) {
        await client.query("ROLLBACK");
        console.error(
          `Database is not empty: ${rows[0].count} scenario(s) already exist. ` +
            "Refusing to seed over existing data. Run `npm run seed -- --reset` to clear the scenario tables and reseed.",
        );
        process.exitCode = 1;
        return;
      }
    }

    const counts = {};
    let total = 0;
    for (const { category, scenarios } of categories) {
      for (const scenario of scenarios) {
        await seedScenario(client, category, scenario);
      }
      counts[category] = scenarios.length;
      total += scenarios.length;
    }

    await client.query("COMMIT");

    for (const category of Object.keys(counts)) {
      console.log(`Seeded ${counts[category]} ${category} scenarios`);
    }
    console.log(`Total scenarios seeded: ${total}`);
  } catch (error) {
    if (client) {
      await client.query("ROLLBACK").catch(() => {});
    }
    console.error("Seeding failed, transaction rolled back:", error.message);
    process.exitCode = 1;
  } finally {
    if (client) client.release();
    await pool.end();
  }
}

main();
