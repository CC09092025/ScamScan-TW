const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");

const ROOT = path.resolve(__dirname, "..");
const IGNORED_DIRECTORIES = new Set([".git", "dist", "docs", "node_modules"]);
const GENERATED_ASSETS = new Set(["/css/output.css"]);

function walk(directory) {
  return fs.readdirSync(directory, { withFileTypes: true }).flatMap((entry) => {
    const fullPath = path.join(directory, entry.name);

    if (entry.isDirectory()) {
      return IGNORED_DIRECTORIES.has(entry.name) ? [] : walk(fullPath);
    }

    return [fullPath];
  });
}

function relative(file) {
  return path.relative(ROOT, file);
}

function read(file) {
  return fs.readFileSync(file, "utf8");
}

function htmlFiles() {
  return walk(ROOT).filter((file) => file.endsWith(".html"));
}

function applicationFiles() {
  return [
    ...walk(path.join(ROOT, "js")),
    ...htmlFiles().filter(
      (file) => !file.includes(`${path.sep}public${path.sep}`),
    ),
  ];
}

function matchingLines(files, pattern) {
  return files.flatMap((file) =>
    read(file)
      .split("\n")
      .flatMap((line, index) =>
        pattern.test(line)
          ? [`${relative(file)}:${index + 1}: ${line.trim()}`]
          : [],
      ),
  );
}

test("scenario data is valid", () => {
  const data = JSON.parse(read(path.join(ROOT, "play", "email", "data.json")));

  assert.ok(Array.isArray(data), "data.json must contain an array");
  assert.ok(data.length > 0, "data.json must contain at least one scenario");

  const ids = new Set();

  data.forEach((scenario, index) => {
    const where = `scenario ${index + 1}`;

    assert.ok(
      Number.isInteger(scenario.id),
      `${where} must have an integer id`,
    );
    assert.ok(!ids.has(scenario.id), `${where} has a duplicate id`);
    ids.add(scenario.id);

    assert.ok(
      typeof scenario.title === "string" && scenario.title.trim(),
      `${where} must have a title`,
    );
    assert.ok(
      scenario.email && typeof scenario.email === "object",
      `${where} must have an email object`,
    );
    assert.ok(
      Array.isArray(scenario.email.paragraphs),
      `${where} must have an email paragraphs array`,
    );
    assert.ok(
      Array.isArray(scenario.redFlags),
      `${where} must have a redFlags array`,
    );

    scenario.redFlags.forEach((redFlag, redFlagIndex) => {
      const flagWhere = `${where}, red flag ${redFlagIndex + 1}`;

      assert.ok(
        typeof redFlag.field === "string" && redFlag.field.trim(),
        `${flagWhere} must have a field`,
      );
      assert.ok(
        typeof redFlag.reason === "string" && redFlag.reason.trim(),
        `${flagWhere} must have a reason`,
      );
    });
  });
});

test("internal links and assets resolve", () => {
  const missing = [];
  const referencePattern = /(?:href|src)="([^"]+)"/g;

  htmlFiles().forEach((file) => {
    const text = read(file);

    for (const match of text.matchAll(referencePattern)) {
      const reference = match[1];

      if (
        !reference ||
        reference.startsWith("#") ||
        /^(?:[a-z][a-z0-9+.-]*:|\/\/)/i.test(reference) ||
        GENERATED_ASSETS.has(reference)
      ) {
        continue;
      }

      const cleanReference = reference.split("#")[0].split("?")[0];
      let target = cleanReference.startsWith("/")
        ? path.join(ROOT, cleanReference)
        : path.resolve(path.dirname(file), cleanReference);

      if (
        cleanReference.endsWith("/") ||
        fs.statSync(target, { throwIfNoEntry: false })?.isDirectory()
      ) {
        target = path.join(target, "index.html");
      }

      if (!fs.existsSync(target)) {
        missing.push(`${relative(file)} -> ${reference}`);
      }
    }
  });

  for (const runtimeFile of [
    "components/footer.html",
    "components/header.html",
    "play/email/data.json",
  ]) {
    if (!fs.existsSync(path.join(ROOT, runtimeFile))) {
      missing.push(`missing runtime file: ${runtimeFile}`);
    }
  }

  assert.deepEqual(
    missing,
    [],
    `Unresolved references:\n${missing.join("\n")}`,
  );
});

test("app has no browser storage or external runtime data sources", () => {
  const files = applicationFiles();

  assert.deepEqual(
    matchingLines(
      files,
      /\b(?:localStorage|sessionStorage|indexedDB)\b|document\.cookie/,
    ),
    [],
    "Browser storage usage was found",
  );

  assert.deepEqual(
    matchingLines(files, /(?:href|src)="https?:\/\//i),
    [],
    "External HTML resources were found",
  );

  assert.deepEqual(
    matchingLines(files, /fetch\(\s*["'`]https?:\/\//i),
    [],
    "External fetch calls were found",
  );
});

test("required accessibility fallbacks are present", () => {
  const emailPage = read(path.join(ROOT, "play", "email", "index.html"));
  const submitPage = read(path.join(ROOT, "submit", "index.html"));
  const homePage = read(path.join(ROOT, "index.html"));

  for (const id of [
    "latest-status",
    "list-status",
    "no-results",
    "result-count",
    "tally",
  ]) {
    const tag = emailPage.match(new RegExp(`<[^>]*id="${id}"[^>]*>`));

    assert.ok(tag, `#${id} must exist on the email page`);
    assert.match(tag[0], /aria-live="polite"/, `#${id} needs aria-live`);
  }

  const formMessage = submitPage.match(/<[^>]*id="form-message"[^>]*>/);

  assert.ok(formMessage, "#form-message must exist on the submit page");
  assert.match(
    formMessage[0],
    /role="alert"/,
    "#form-message needs role=alert",
  );

  assert.match(
    homePage,
    /<noscript>/i,
    "The home page needs a noscript message",
  );
  assert.match(
    emailPage,
    /<noscript>/i,
    "The email page needs a noscript message",
  );
});
