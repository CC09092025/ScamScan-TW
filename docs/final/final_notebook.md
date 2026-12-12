# Studio Project 1, Final Submission and Showcase: Project Notebook

> **How to use this notebook.** Replace every line that says `YOUR ANSWER HERE` (and delete the grey instruction lines that start with `>`) with your own work. Keep the headings. Commit after each part. Do not leave any instruction text in your final version. Save this file in the root of your repository as `notebook-final.md`.

**Student name:** Cartert Atkins
**GitHub username:** CC09092025
**Project name:** ScamScan
**Live site:** https://...
**Repository:** https://github.com/CC09092025/ScamScan-TW

> This notebook is my own individual work. I wrote my own plan, code, tests and reflections. I can explain every line of my code.

---

## Part 0: Set Up and Plan the Work

### 0.1 My repository

> Note: I have already released v0.3.0, which added the game functionality to the app along with some other improvements. I'll be using v0.3.0 as the starting point and v0.4.0 as the new release, incorporating the items from the final notebook.

```text
~/Projects/ScamScan-TW main* ≡
❯ git status
On branch main
Your branch is up to date with 'origin/main'.

Untracked files:
  (use "git add <file>..." to include in what will be committed)
        docs/final/

nothing added to commit but untracked files present (use "git add" to track)

~/Projects/ScamScan-TW main* ≡
❯ git tag
v0.1.0
v0.2.0
v0.3.0

~/Projects/ScamScan-TW main* ≡
❯ git log v0.3.0..HEAD --oneline | wc -l
0
```

### 0.2 My tools

```text
~/Projects/ScamScan-TW main* ≡
❯ node -v
v26.15.0

~/Projects/ScamScan-TW main* ≡
❯ npm -v
12.2.3

~/Projects/ScamScan-TW main* ≡
❯ curl --version | head -1
curl 8.24.0 (x86_64-pc-linux-gnu) libcurl/8.24.0 OpenSSL/4.1.1 zlib/1.3.1.zlib-ng brotli/1.2.1 zstd/1.6.0 libidn2/2.3.8 libpsl/0.21.5 libssh2/1.11.1 nghttp2/1.71.0 ngtcp2/1.26.0 nghttp3/1.19.0 mit-krb5/1.22.2
```

- **Render account created and connected to GitHub:** Yes.
- **How I will send test requests (curl, curl.exe or Postman):** Insomnia (alternative to Postman)

### 0.3 My database platform

- **Platform I chose for development (local PostgreSQL, or the name of a hosted service):** Local PostgreSQL 16 (Docker).
- **How I will run SQL (psql, a GUI such as pgAdmin, or the provider's SQL editor):** psql command-line client.
- **Why I chose it (one sentence):** I chose local PostgreSQL because I have some experience setting up and configuring a PostgreSQL server through my Forgejo installation, as well as working with Docker components and containers.

### 0.4 My five issues

> Edit your three open Milestone 2 issues so they become the best-fitting of these five, and create the rest. Every issue gets a specific title.

| Issue                    | Title (as written on GitHub)                   | Branch                   | Pull Request closes it?                      |
| ------------------------ | ---------------------------------------------- | ------------------------ | -------------------------------------------- |
| Server (Parts 2 and 3)   | Set Up Express Server and Scenario API         | `feature/server-api`     | Yes                                          |
| Database (Part 4)        | Implement PostgreSQL Persistence for Scenarios | `feature/database`       | Yes                                          |
| Connect (Part 5)         | Connect ScamScan Frontend to Backend API       | `feature/connect-client` | Yes                                          |
| Deploy (Parts 4.9 and 7) | Deploy ScamScan to Render                      | `feature/deploy`         | Closed by me, with the live URL in a comment |
| Docs (Part 8)            | Complete Project Documentation and Showcase    | `feature/docs-showcase`  | Yes                                          |

**Issue numbers:** Server #__ , Database #__ , Connect #__ , Deploy #__ , Docs #__

### 0.5 Starter files

```text
(git status --short   after you copy the starter files into the repository)
```

---

## Part 1: Plan Before You Code

### 1.1 API spec

> One row per request. Use your own plural noun in the paths (for example `/offers`). Write the exact messages now, and use them exactly in the code. The messages for the Add rules are the same ones you wrote in Milestone 2, in the same order.

**My resource name (plural, lower case):** scenarios

| Method and path               | What it does                                                      | What the browser sends                                                                                | Success: status and body                                                           | Errors: status and exact body                                                                                                                                                                                              |
| ----------------------------- | ----------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| GET `/api/scenarios`          | Retrieves all available email scenarios from the database.        | Nothing                                                                                               | `200 OK` with a JSON array containing the scenarios.                               | `500 Internal Server Error` if the server or database encounters an error.                                                                                                                                                 |
| POST `/api/submissions`       | Submits a new email scenario for review.                          | An authenticated request containing a JSON object with the scenario's fields.                         | `201 Created` with the newly created scenario as JSON.                             | `400 Bad Request` if the submitted scenario fails validation. `401 Unauthorized` if the user is not logged in. `500 Internal Server Error` if the server or database encounters an error.                                  |
| POST `/api/accounts`          | Creates a new user account.                                       | A JSON object containing the user's account details, such as a username, email address, and password. | `201 Created` with the newly created account as JSON, excluding the password.      | `400 Bad Request` if the submitted account details are invalid. `409 Conflict` if the username or email address is already registered. `500 Internal Server Error` if the server or database encounters an error.          |
| POST `/api/auth/login`        | Authenticates an existing user and establishes a login session.   | A JSON object containing the user's email address and password.                                       | `200 OK` with the authenticated user's account details and an established session. | `400 Bad Request` if required credentials are missing. `401 Unauthorized` if the credentials are incorrect. `500 Internal Server Error` if the server encounters an error.                                                 |
| DELETE `/api/submissions/:id` | Deletes a pending submission belonging to the authenticated user. | An authenticated request identifying the submission through the URL.                                  | `204 No Content` with an empty response body.                                      | `401 Unauthorized` if the user is not logged in. `404 Not Found` if the submission does not exist or does not belong to the authenticated user. `500 Internal Server Error` if the server or database encounters an error. |

- **What my server does when DELETE gets an id that does not exist (204 as in Outcome 8, or 404), and why:** Returns 404 Not Found because no submission exists with the supplied ID, so there is nothing to delete.
- **Which fields the form sends, and which fields the database fills in by itself (defaults):** The form sends the scenario name, scenario type, description, body, predicted difficulty, and classification (scam or legitimate). All six fields are required. The database generates the submission ID, records the submission date and time, and associates the submission with the authenticated user's account ID.
- **The Remove button text, and the exact message if a remove fails:** The button will display "Remove". If the removal fails, the browser will display "Unable to remove submission. Please try again."
- **The exact message when the browser cannot reach the server at all (add, remove and load):** We are experiencing issues contacting the server. We apologize for the inconvenience. Please try again later.

### 1.2 Data model

> Step 1: entities. Step 2: attributes, which become columns. Step 3: relationships, which become foreign keys. Use lower-case column names with no spaces, the same as your Milestone 2 field names. If a field name had capital letters (for example `ownerName`), rename it everywhere first.

**Entity I need to remember (one table):** YOUR ANSWER HERE

| JSON field (Milestone 2) | Column name          | SQL type     | Constraint or default     | Why                                                                                                                                         |
| ------------------------ | -------------------- | ------------ | ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| id                       | id                   | SERIAL       | PRIMARY KEY               | Unique identifier for each submission.                                                                                                      |
| name                     | name                 | VARCHAR(255) | NOT NULL                  | Stores the scenario name.                                                                                                                   |
| type                     | type                 | VARCHAR(100) | NOT NULL                  | Identifies the type of scenario.                                                                                                            |
| description              | description          | TEXT         | NOT NULL                  | Stores the scenario description.                                                                                                            |
| body                     | body                 | TEXT         | NOT NULL                  | Stores the email body.                                                                                                                      |
| predicted_difficulty     | predicted_difficulty | VARCHAR(50)  | NOT NULL                  | Stores the predicted difficulty.                                                                                                            |
| is_scam                  | is_scam              | BOOLEAN      | NOT NULL                  | Identifies whether the scenario is a scam or legitimate.                                                                                    |
| user_id                  | user_id              | INTEGER      | NOT NULL, FOREIGN KEY     | Identifies the account that submitted the scenario.                                                                                         |
| submitted_at             | submitted_at         | TIMESTAMP    | DEFAULT CURRENT_TIMESTAMP | Records when the submission was created.                                                                                                    |
| status                   | status               | VARCHAR(20)  | DEFAULT 'pending'         | Tracks whether the submission is pending, approved, or rejected.                                                                            |
| specific_data            | specific_data        | JSONB        | DEFAULT '{}'::jsonb       | Stores additional category-specific information in a flexible JSON structure without requiring new database columns for each scenario type. |

**Second entity (on paper, in my own project):**

| Column Name   | SQL type     | Constraints / Default     | Why                                                                |
| ------------- | ------------ | ------------------------- | ------------------------------------------------------------------ |
| id            | SERIAL       | PRIMARY KEY               | Unique identifier for each account.                                |
| username      | VARCHAR(50)  | NOT NULL, UNIQUE          | Stores the user's username.                                        |
| email         | VARCHAR(255) | NOT NULL, UNIQUE          | Stores the user's email address.                                   |
| password_hash | VARCHAR(255) | NOT NULL                  | Stores the securely hashed password, never the plaintext password. |
| created_at    | TIMESTAMP    | DEFAULT CURRENT_TIMESTAMP | Records when the account was created.                              |
| last_login_at | TIMESTAMP    | Nullable                  | Records the user's most recent successful login.                   |
| can_submit    | BOOLEAN      | DEFAULT TRUE              | Determines whether the account is allowed to submit scenarios.     |

![](second_table.jpg)

**The relationship between the two (one-to-many: which side is "one", which side is "many"):** One account can have many submissions, but each submission belongs to one account. The user_id column in the submissions table acts as a foreign key referencing the id column in the accounts table.

```sql
CREATE TABLE accounts (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login_at TIMESTAMP,
    can_submit BOOLEAN NOT NULL DEFAULT TRUE
);
```

> The SQL above is the second table's `CREATE TABLE` including the foreign key line. Writing it is required. Building it is a bonus.

### 1.3 Test plan

> Write these BEFORE the code. Keep the same ids when you run them in Part 6. At least 12 API tests, plus the persistence and live tests. Your 15 tests from Milestone 2 (S, F and A) stay in the plan and are re-run in Part 6.

| ID  | Layer    | Do this                                                                                                    | You should see                                                                                        |
| --- | -------- | ---------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------- |
| G1  | API      | Send `GET /api/scenarios` when approved scenarios exist.                                                   | `200 OK` with a JSON array containing the available scenarios.                                        |
| G2  | API      | Send `GET /api/scenarios` when no approved scenarios exist.                                                | `200 OK` with an empty JSON array (`[]`).                                                             |
| P1  | API      | Send `POST /api/accounts` with valid account details.                                                      | `201 Created` with the new account's details, excluding the password.                                 |
| P2  | API      | Send `POST /api/accounts` using an existing username or email address.                                     | `409 Conflict` with an error message indicating the username or email is already registered.          |
| P3  | API      | Send `POST /api/auth/login` with valid credentials.                                                        | `200 OK` with the authenticated account details and an established session.                           |
| P4  | API      | Send `POST /api/auth/login` with an incorrect password.                                                    | `401 Unauthorized` with an error message indicating the credentials are incorrect.                    |
| P5  | API      | Send `POST /api/submissions` with valid scenario details while authenticated.                              | `201 Created` with the newly created submission as JSON.                                              |
| P6  | API      | Send `POST /api/submissions` with a missing required field.                                                | `400 Bad Request` with an error message indicating the submission failed validation.                  |
| D1  | API      | Send `DELETE /api/submissions/:id` for an existing pending submission belonging to the authenticated user. | `204 No Content` with an empty response body.                                                         |
| D2  | API      | Send `DELETE /api/submissions/:id` using an ID that does not exist.                                        | `404 Not Found` with an error message indicating the submission was not found.                        |
| D3  | API      | Send `DELETE /api/submissions/:id` for a submission belonging to another account.                          | `404 Not Found` with an error message indicating the submission was not found.                        |
| X1  | API      | Send a request to an API path that does not exist.                                                         | `404 Not Found` with an error message indicating the requested endpoint does not exist.               |
| R1  | Database | Submit an item, restart the server, and retrieve the relevant database record.                             | The submitted item remains in the database after the server restarts.                                 |
| R2  | Page     | Submit an item through the page, reload the page, and check its persisted status.                          | The submission remains stored in the database after reloading the page.                               |
| L1  | Live     | Run G1, P1 and D1 against the live address.                                                                | The live API returns the expected responses for all three requests.                                   |
| RM1 | Page     | Press Remove on a card belonging to the authenticated user.                                                | The submission is removed successfully and disappears from the page.                                  |
| RM2 | Page     | Press Remove on a card while a search is active.                                                           | The correct submission is removed, and the search results update without displaying the deleted card. |

### 1.4 "Done when" checklists

> Three checks for each issue, copied from your test plan. Paste what you wrote on GitHub.

| Issue    | "Done when" (three checks, with test ids)                                                                                                                                                                                                                                     |
| -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Server   | 1. `G1`: GET `/api/scenarios` returns `200 OK` with a JSON array of available scenarios. <br>2. `P1`: POST `/api/accounts` creates an account and returns `201 Created` without exposing the password. <br>3. `X1`: Requests to nonexistent API paths return `404 Not Found`. |
| Database | 1. `P5`: Valid submissions are stored in the database and return `201 Created`. <br>2. `R1`: Submitted records remain in the database after restarting the server. <br>3. `R2`: Submissions remain available after reloading the page.                                        |
| Connect  | 1. `G1`: The frontend retrieves and displays approved scenarios from the backend. <br>2. `P5`: Authenticated users can submit scenarios through the frontend. <br>3. `RM1`: Users can remove their own pending submissions through the frontend.                              |
| Deploy   | 1. `L1`: GET `/api/scenarios` works against the live API. <br>2. `L1`: Account creation works against the live API. <br>3. `L1`: Deleting an existing submission works against the live API.                                                                                  |
| Docs     | 1. The README explains the project's purpose, features, and setup instructions. <br>2. The README documents the API endpoints and their expected requests and responses. <br>3. The README includes the live deployment URL and project showcase information.                 |

---

## Part 2: A Node Project (Outcome 7)

### 2.1 Node is not the browser

```text
Welcome to Node.js v26.15.0.
Type ".help" for more information.
> document
Uncaught ReferenceError: document is not defined
> typeof document
'undefined'
> typeof window
'undefined'
> typeof process
'object'
> process.argv.length
1
```

```text
~/Projects/ScamScan-TW main* ≡
❯ touch hello.js

~/Projects/ScamScan-TW main* ≡
❯ cat hello.js
console.log("Hello from Node for Final Project Notebook!");

~/Projects/ScamScan-TW main* ≡
❯ node hello.js
Hello from Node for Final Project Notebook!

~/Projects/ScamScan-TW main* ≡
❯ rm -rf hello.js
```

```text
I had to modify the command given in the notebook because with JSON.parse() it gave an error.
~/Projects/ScamScan-TW main* ≡ 1m 19s
❯ node -e "const fs = require('fs'); const data = fs.readFileSync('docs/m2/m2_notebook.md', 'utf8'); console.log(data.length)"
97139
```

- **Where did the console.log text appear, and why is that different from Outcome 5:** YOUR ANSWER HERE
- **Why can a Node script read my files, but a script in a web page cannot:** YOUR ANSWER HERE

### 2.2 `.gitignore` first

```text
~/Projects/ScamScan-TW main* ≡
❯ cat .gitignore
# Dependencies
node_modules/

# Distribution Folder
dist/

# Generated Tailwind CSS
css/output.css

# Environment variables
.env
.env.*

# IDE / editor
.vscode/
.idea/

# OS files
.DS_Store
Thumbs.db
```

```text
npm had already been installed so I could demonstrate it before 2.3

~/Projects/ScamScan-TW main* ≡
❯ git status --short -- node_modules/

~/Projects/ScamScan-TW main* ≡
❯
```

- **Why does `node_modules/` not belong in Git, and how does a teammate get the packages back:** `node_modules/` contains installed dependencies, which can be quite large and would unnecessarily inflate the repository. Instead, Git tracks `package.json` and `package-lock.json`, allowing a teammate to restore the required packages by running `npm install` after cloning the project.
- **Why does `.env` go in the same file:** `.env` often contains sensitive configuration details, most importantly API keys, which function like passwords for the services being used. If these keys become publicly available, unauthorized individuals could use them to access those services, potentially resulting in data exposure or unexpected charges.

### 2.3 package.json and npm

```text
~/Projects/ScamScan-TW feature/server-api* ≡
❯ cat package.json
{
  "name": "scamscantw",
  "version": "1.0.0",
  "description": "",
  "main": "index.js",
  "scripts": {
    "dev": "vite",
    "server": "node server/index.js",
    "server:dev": "nodemon server/index.js",
    "build": "npm run tailwind:build && vite build",
    "preview": "vite preview",
    "tailwind": "npx @tailwindcss/cli -i ./src/input.css -o ./css/output.css --watch",
    "tailwind:build": "npx @tailwindcss/cli -i ./src/input.css -o ./css/output.css --minify"
  },
  "keywords": [],
  "type": "commonjs",
  "dependencies": {
    "@tailwindcss/cli": "^4.3.4",
    "express": "^5.3.0",
    "lucide": "^1.68.0",
    "tailwindcss": "^4.3.4"
  },
  "allowScripts": {
    "tailwindcss@4.3.4": true,
    "@parcel/watcher@2.6.0": true
  },
  "devDependencies": {
    "eslint": "^10.16.0",
    "eslint-plugin-perfectionist": "^5.13.0",
    "nodemon": "^3.1.11",
    "prettier": "^3.9.10",
    "prettier-plugin-tailwindcss": "^0.8.1",
    "vite": "^8.3.5"
  }
}
```

```text
~/Projects/ScamScan-TW feature/server-api* ≡
❯ ls node_modules | wc -l
184

~/Projects/ScamScan-TW feature/server-api* ≡
❯ ls package-lock.json
.rw-r--r-- 135k tou 11 Dec 22:02  package-lock.json
```

- **What `package-lock.json` is for:** While `package.json` specifies dependencies and the acceptable version ranges for them, `package-lock.json` records the exact versions installed, including their dependencies. This ensures that developers install consistent versions of packages, preventing unexpected differences between development environments.
- **What `npm start` runs, and why it is better than everyone typing the file name:** `npm start` runs the command defined under the `start` script in `package.json`. This makes starting the application more consistent and convenient because developers do not need to remember the entry-point filename or the exact command required to run it.

### 2.4 My first module

```js
"use strict";

const SCENARIO_TYPES = [
  "email",
  "investments",
  "job-offers",
  "online-listings",
  "phone-calls",
  "qr-codes",
  "social-media",
  "text",
  "websites",
];

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const ATTACHMENT_PATTERN = /[\s/\\]/;

function trimmedString(value) {
  return typeof value === "string" ? value.trim() : null;
}

function isPlainObject(value) {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

// Mirrors the required-field handling in submit/index.html, except that
// non-string values are rejected rather than coerced.
function requiredString(value) {
  const trimmed = trimmedString(value);
  return trimmed ? trimmed : null;
}

function validateItem(body) {
  if (!isPlainObject(body)) {
    return "This field is required.";
  }

  // Scenario basics, in the same order as the form fields.
  const scenarioName = requiredString(body.scenarioName);
  if (!scenarioName) {
    return "This field is required.";
  }
  if (scenarioName.length > 100) {
    return "This field is too long.";
  }

  const scenarioType = requiredString(body.scenarioType);
  if (!scenarioType) {
    return "This field is required.";
  }
  if (!SCENARIO_TYPES.includes(scenarioType)) {
    return "Choose a type of scenario.";
  }

  const description = requiredString(body.description);
  if (!description) {
    return "This field is required.";
  }
  if (description.length > 300) {
    return "This field is too long.";
  }

  const scenarioBody = requiredString(body.body);
  if (!scenarioBody) {
    return "This field is required.";
  }

  // The email fields, attachments, and button are only enabled (and
  // therefore only validated/submitted) for email scenarios.
  if (scenarioType === "email") {
    const emailSenderName = requiredString(body.emailSenderName);
    if (!emailSenderName) {
      return "This field is required.";
    }
    if (emailSenderName.length > 100) {
      return "This field is too long.";
    }

    const emailSenderAddress = requiredString(body.emailSenderAddress);
    if (!emailSenderAddress) {
      return "This field is required.";
    }
    if (
      emailSenderAddress.length > 150 ||
      !EMAIL_PATTERN.test(emailSenderAddress)
    ) {
      // A sender address that is too long cannot be a valid submission;
      // report the email-format message used by the frontend for a
      // present-but-invalid address, unless only the length is wrong.
      if (EMAIL_PATTERN.test(emailSenderAddress)) {
        return "This field is too long.";
      }
      return "Enter a valid email address.";
    }

    // Reply-To is optional, but must be valid if supplied.
    if (
      body.emailReplyToAddress !== undefined &&
      body.emailReplyToAddress !== null
    ) {
      const emailReplyToAddress = trimmedString(body.emailReplyToAddress);
      if (emailReplyToAddress === null) {
        return "Enter a valid email address.";
      }
      if (emailReplyToAddress) {
        if (!EMAIL_PATTERN.test(emailReplyToAddress)) {
          return "Enter a valid email address.";
        }
        if (emailReplyToAddress.length > 150) {
          return "This field is too long.";
        }
      }
    }

    // Attachments are optional. The frontend submits them as an
    // `attachments` array of file-name strings; the untransformed
    // `attachmentName[]` / `attachmentName` field names are also accepted.
    let attachments;
    if (body.attachments !== undefined) {
      attachments = body.attachments;
    } else if (body["attachmentName[]"] !== undefined) {
      attachments = body["attachmentName[]"];
    } else if (body.attachmentName !== undefined) {
      attachments = body.attachmentName;
    }

    if (attachments !== undefined && attachments !== null) {
      const attachmentList =
        typeof attachments === "string" && body.attachments === undefined
          ? [attachments]
          : attachments;

      if (!Array.isArray(attachmentList)) {
        return "Enter a file name only, e.g. attachment.png.";
      }

      for (const attachment of attachmentList) {
        const name = trimmedString(attachment);
        if (name === null) {
          return "Enter a file name only, e.g. attachment.png.";
        }
        if (name && ATTACHMENT_PATTERN.test(name)) {
          return "Enter a file name only, e.g. attachment.png.";
        }
        if (name.length > 150) {
          return "This field is too long.";
        }
      }
    }

    // The button is optional, but its name and URL must be given
    // together. The frontend submits this as `button: { label, url }`
    // (or null); the flat `buttonLabel` / `buttonUrl` fields are also
    // accepted.
    let buttonLabel;
    let buttonUrl;
    let hasButton = body.button !== undefined && body.button !== null;
    let buttonIsInvalidType = false;

    if (body.button !== undefined && body.button !== null) {
      if (!isPlainObject(body.button)) {
        buttonIsInvalidType = true;
      } else {
        buttonLabel =
          body.button.label !== undefined
            ? body.button.label
            : body.button.name !== undefined
              ? body.button.name
              : body.button.buttonLabel;
        buttonUrl =
          body.button.url !== undefined
            ? body.button.url
            : body.button.buttonUrl;
      }
    }

    // Flat fields, when present, take precedence over the nested shape.
    if (body.buttonLabel !== undefined || body.buttonUrl !== undefined) {
      buttonLabel = body.buttonLabel;
      buttonUrl = body.buttonUrl;
      hasButton = true;
      buttonIsInvalidType = false;
    }

    if (buttonIsInvalidType) {
      return "Enter a name for this button.";
    }

    if (hasButton || buttonLabel !== undefined || buttonUrl !== undefined) {
      const label = trimmedString(buttonLabel);
      const url = trimmedString(buttonUrl);

      if (
        (buttonLabel !== undefined && buttonLabel !== null && label === null) ||
        (buttonUrl !== undefined && buttonUrl !== null && url === null)
      ) {
        // Preserve the frontend's per-field format messages for
        // present-but-non-string values.
        if (buttonUrl !== undefined && buttonUrl !== null && url === null) {
          return "Enter a full link starting with http:// or https://.";
        }
        return "Enter a name for this button.";
      }

      // Format validation happens in the frontend's field loop, before
      // the name/URL pairing check below.
      if (url) {
        try {
          const parsedUrl = new URL(url);
          if (!["http:", "https:"].includes(parsedUrl.protocol)) {
            throw new Error();
          }
        } catch {
          return "Enter a full link starting with http:// or https://.";
        }
        if (url.length > 300) {
          return "This field is too long.";
        }
      }

      if (label && label.length > 60) {
        return "This field is too long.";
      }

      const hasButtonName = Boolean(label);
      const hasButtonUrl = Boolean(url);

      if (hasButtonName !== hasButtonUrl) {
        if (hasButtonName) {
          return "Enter the URL for this button.";
        }
        return "Enter a name for this button.";
      }
    }
  }

  // Predicted difficulty.
  const difficulty = trimmedString(body.difficulty);
  if (!difficulty || !["easy", "hard", "medium"].includes(difficulty)) {
    return "Choose a predicted difficulty.";
  }

  // Scam / legitimate selection.
  const verdict = trimmedString(body.verdict);
  if (!verdict || !["legitimate", "scam"].includes(verdict)) {
    return "Choose Scam or Legitimate.";
  }

  return "";
}

module.exports = validateItem;
module.exports.validateItem = validateItem;
```

```text
(four calls of validateItem from the terminal, one for each rule and one good one: the exact output of each)
```

```text
Missing required scenario name
~/Projects/ScamScan-TW feature/server-api* ≡
❯ node -e 'const validateItem = require("./js/validateItem"); console.log(JSON.stringify(validateItem({scenarioType:"email",description:"Test description",body:"Test body",emailSenderName:"Test Sender",emailSenderAddress:"sender@example.com",difficulty:"easy",verdict:"scam"})));'
"This field is required."

Invalid sender email address
~/Projects/ScamScan-TW feature/server-api* ≡
❯ node -e 'const validateItem = require("./js/validateItem"); console.log(JSON.stringify(validateItem({scenarioName:"Test scenario",scenarioType:"email",description:"Test description",body:"Test body",emailSenderName:"Test Sender",emailSenderAddress:"invalid-email",difficulty:"easy",verdict:"scam"})));'
"Enter a valid email address."

Button name provided without a URL
~/Projects/ScamScan-TW feature/server-api* ≡
❯ node -e 'const validateItem = require("./js/validateItem"); console.log(JSON.stringify(validateItem({scenarioName:"Test scenario",scenarioType:"email",description:"Test description",body:"Test body",emailSenderName:"Test Sender",emailSenderAddress:"sender@example.com",button:{label:"Verify account",url:""},difficulty:"easy",verdict:"scam"})));'
"Enter the URL for this button."

Valid scenario submission
~/Projects/ScamScan-TW feature/server-api* ≡
❯ node -e 'const validateItem = require("./js/validateItem"); console.log(JSON.stringify(validateItem({scenarioName:"Test scenario",scenarioType:"email",description:"Test description",body:"Test email body",emailSenderName:"Test Sender",emailSenderAddress:"sender@example.com",attachments:["invoice.pdf"],button:{label:"View invoice",url:"https://example.com"},difficulty:"medium",verdict:"scam"})));'
""
```

- **What the `./` tells Node:** ./ tells Node to look for the file or directory relative to the current working directory.
- **Why my validator returns a message and not true or false:** The validator returns a descriptive error message so the API can tell the client exactly why the submission failed. An empty string ("") indicates that validation passed, while a non-empty string identifies the first validation error.

```text
~/Projects/ScamScan-TW feature/server-api ≡
❯ git log v0.3.0..HEAD --oneline | wc -l
3
```

---

## Part 3: A Server That Answers (Outcome 8)

### 3.1 Hello Express

- **The address I opened, and what the browser showed:** http://localhost:5000 and it shows a basic "Server is running." message. Had to change the PORT because 3000 is already used on my PC for Forgejo, creating a conflict.
- **What the terminal printed when I opened it:** GET /
- **What `req` and `res` are, in one line each:** `req` represents the incoming HTTP request from the client, while `res` represents the HTTP response the server sends back to the client.

### 3.2 Middleware

```js
app.use((req, res, next) => {
  console.log(req.method + " " + req.path);
  next();
});

app.use(express.static("public"));
app.use(express.json());
```

- **What the logging middleware prints for a missing page, and why it still prints:** GET /fafeafea. It can be useful, especially if paired with the HTTP status, either to see if there's any suspicious activity (large activity requesting non-existant endpoints) or errors, like a dead path being presented to the user.
- **Why `express.static("public")` and `express.json()` are registered before the routes:** They are registered before the routes so the middleware can process incoming requests first. express.static() serves website files, while express.json() parses JSON request bodies so routes can access the submitted data through req.body.

### 3.3 Data in memory

```text
~/Projects/ScamScan-TW feature/server-api* ≡
❯ node -e "let t = [{ id: 1 }, { id: 2 }]; t = t.filter(x => x.id !== 1); t.push({ id: t.length + 1 }); console.log(JSON.stringify(t))"
[{"id":2},{"id":2}]
```

- **Why I use a `nextId` counter and not `length + 1`:** Because deleting items changes the array's length, `length + 1` can generate duplicate IDs. A `nextId` counter keeps IDs unique by continuing from the highest previously assigned ID.

### 3.4 to 3.6 My three routes

```js
YOUR ANSWER HERE
```

- **What happened when I took `Number()` away in the delete route, and what the client saw:** YOUR ANSWER HERE

### 3.7 Tests with curl (or Postman)

> Paste each command and the answer. Use `-i` so the status line shows.

```text
(G1: the list)
```

```text
(P1: a good POST)
```

```text
(P2 to P6: every refused POST, one after the other)
```

```text
(D1: a DELETE, then the list again)
```

```text
(D2 and D3, and X1: the wrong path)
```

### 3.8 Query strings

```text
(a request with ?x=1&y=two, and what the terminal printed from req.query)
```

- **Where in the request does each of these live: `req.params`, `req.query`, `req.body`:** YOUR ANSWER HERE

### 3.9 Express serves my Milestone 2 site

- **The address of my page now (no Live Server):** YOUR ANSWER HERE
- **What the Network panel showed for the data request, and what is the same and different from Milestone 2:** YOUR ANSWER HERE

### 3.10 Restart test

- **What I added, what happened after the server restarted, and why:** YOUR ANSWER HERE

```text
(git log v0.2.0..HEAD --oneline | wc -l   after the merge of feature/server-api: expect about 12)
```

---

## Part 4: A Database That Remembers (Outcome 9)

### 4.1 My development database

- **Connection string, with the password and host hidden (keep the shape):** `postgres://USER:***@HOST:PORT/NAME`
- **Proof that .env is ignored:**

```text
(git check-ignore -v .env)
```

### 4.2 schema.sql

```sql
YOUR ANSWER HERE
```

```text
(the output that shows the table's columns: \d tablename in psql, or the same information from your tool)
```

### 4.3 seed.sql

```sql
YOUR ANSWER HERE
```

```text
(SELECT count(*) FROM yourtable;   and the row that has the tricky text)
```

### 4.4 Constraints at work

```text
(the error when you INSERT a row with no value for a NOT NULL column)
```

```text
(what happened when you INSERT a row with an empty title '' , and the SQL that removed it)
```

- **What NOT NULL stops, and what it does not stop:** YOUR ANSWER HERE
- **Why I still need validation on the server:** YOUR ANSWER HERE

### 4.5 Connecting from Node

```text
(the output of the one-line connection test, SELECT NOW())
```

- **What the dotenv message says when the .env file is missing:** YOUR ANSWER HERE

### 4.6 My routes with PostgreSQL

```js
YOUR ANSWER HERE
```

```text
(a POST whose title is  x'); DROP TABLE yourtable;--   and the list afterwards)
```

- **What a parameterized query is, and what SQL injection would have done without it:** YOUR ANSWER HERE
- **Why `RETURNING *`, why `result.rows[0]`, and why `ORDER BY id`:** YOUR ANSWER HERE

### 4.7 Persistence

- **What I added, what I did to the server, and what the list showed afterwards. How is this different from 3.10:** YOUR ANSWER HERE

### 4.8 Port and Pull Request

```text
(PORT=4000 npm start   or the Windows form: the line that proves the port comes from the environment)
```

- **The Pull Request link, and the line in it that closes the Database issue:** YOUR ANSWER HERE

```text
(git log v0.2.0..HEAD --oneline | wc -l   after the merge of feature/database: expect about 20)
```

### 4.9 My first deploy

- **Where my production database lives (Render PostgreSQL), its region, the date I created it, and the date it expires (30 days later):** YOUR ANSWER HERE
- **Which address the web service uses, and which one I used from my computer to run my SQL files (internal or external), and why:** YOUR ANSWER HERE
- **The names of the settings in the Render dashboard (names only, no values), and whether I needed DATABASE_SSL:** YOUR ANSWER HERE

```text
(how I ran schema.sql and seed.sql against the production database, and the output of SELECT count(*))
```

```text
(curl -i https://MY-LIVE-ADDRESS/items   the status line and the first line of the answer)
```

- **Anything that went wrong on the first deploy, how I found out, and the fix (or "nothing"):** YOUR ANSWER HERE

---

## Part 5: Connect the Page to the Server (Outcome 10)

### 5.1 Load from the server

```js
YOUR ANSWER HERE
```

- **The request the Network panel now shows (method, path, status, type):** YOUR ANSWER HERE
- **Why the path is `/items`-style and not a full address with localhost:** YOUR ANSWER HERE
- **Proof that no script still asks for the old data file:**

```text
(grep -n "data.json" public/*.js   should print nothing)
```

### 5.2 Add through the server

```js
YOUR ANSWER HERE
```

- **Why the page checks the form AND the server checks it again:** YOUR ANSWER HERE
- **Where the new item's id comes from now:** YOUR ANSWER HERE
- **What the form shows when the server refuses (I tested it with the browser checks off, or with curl):** YOUR ANSWER HERE

### 5.3 Remove

```js
YOUR ANSWER HERE
```

- **Why the page checks the status code 204, and what it does if it is something else:** YOUR ANSWER HERE

### 5.4 Mark (still only in the browser)

- **What happens to a mark after I reload, and why:** YOUR ANSWER HERE
- **Where this limitation appears in my README, and what the fix would be:** YOUR ANSWER HERE

### 5.5 Trace one click through every layer

> Fill in the file and line (or the screenshot name) where each step happens in YOUR project.

| Step | What happens                                                   | Built in  | Where in my project |
| ---- | -------------------------------------------------------------- | --------- | ------------------- |
| 1    | The submit event fires and `preventDefault()` stops the reload | 5.3       |                     |
| 2    | The values are read and checked in the browser                 | 5.1, 5.2  |                     |
| 3    | `fetch` sends a POST request                                   | 6.2, 10.1 |                     |
| 4    | The request travels the network (method, path, headers, body)  | 1.1       |                     |
| 5    | Middleware runs in order: log, then `express.json()`           | 8.2       |                     |
| 6    | The route handler runs and the server checks the data          | 8.1, 7.3  |                     |
| 7    | `pool.query` runs an INSERT against PostgreSQL                 | 9.2       |                     |
| 8    | The database makes the id and returns the row                  | 9.1       |                     |
| 9    | Express answers 201 with the new row as JSON                   | 8.4       |                     |
| 10   | The `fetch` Promise resolves and the body is parsed            | 6.2, 6.3  |                     |
| 11   | The card is built and appears, with no reload                  | 5.2       |                     |

```text
(the terminal lines from the server for one add, in order)
```

### 5.6 Pull Request

```text
(git log v0.2.0..HEAD --oneline | wc -l   after the merge of feature/connect-client: expect about 26)
```

---

## Part 6: Test, Break and Debug

### 6.1 Test results

> Run every test from your plan (1.3), and your 15 tests from Milestone 2. Mark Pass or Fail. A failure that you found and fixed is a good sign.

| ID  | Pass or fail | If fail: what was wrong, and the commit that fixed it |
| --- | ------------ | ----------------------------------------------------- |
| G1  |              |                                                       |
| G2  |              |                                                       |
| P1  |              |                                                       |
| P2  |              |                                                       |
| P3  |              |                                                       |
| P4  |              |                                                       |
| P5  |              |                                                       |
| P6  |              |                                                       |
| D1  |              |                                                       |
| D2  |              |                                                       |
| D3  |              |                                                       |
| X1  |              |                                                       |
| R1  |              |                                                       |
| R2  |              |                                                       |
| L1  |              |                                                       |
| RM1 |              |                                                       |
| RM2 |              |                                                       |

| Milestone 2 tests | Pass or fail | Notes |
| ----------------- | ------------ | ----- |
| S1 to S5 (Show)   |              |       |
| F1 to F5 (Find)   |              |       |
| A1 to A5 (Add)    |              |       |

### 6.2 Status codes

| Request                                     | Status I saw | Where I read it (curl, Network panel or terminal) | What it tells me about where to look |
| ------------------------------------------- | ------------ | ------------------------------------------------- | ------------------------------------ |
| A good GET                                  |              |                                                   |                                      |
| A good POST                                 |              |                                                   |                                      |
| A refused POST                              |              |                                                   |                                      |
| A good DELETE                               |              |                                                   |                                      |
| A wrong path                                |              |                                                   |                                      |
| A request while the database is unreachable |              |                                                   |                                      |

### 6.3 Break it on purpose

> Do this on a scratch branch called `experiment/break-it`. Never merge it. Delete it when you are done.

| Break                                       | What I predicted | What the page showed | What the Network panel showed | What the terminal showed | Layer where the bug lives | Fix |
| ------------------------------------------- | ---------------- | -------------------- | ----------------------------- | ------------------------ | ------------------------- | --- |
| (a) `fetch("/item")` (a missing letter)     |                  |                      |                               |                          |                           |     |
| (b) `express.json()` moved below the routes |                  |                      |                               |                          |                           |     |
| (c) No `return` after the 400               |                  |                      |                               |                          |                           |     |
| (d) A wrong database address in `.env`      |                  |                      |                               |                          |                           |     |

- **For break (c): what was in my database afterwards, and the SQL that found it:** YOUR ANSWER HERE

### 6.4 My debug card

> Five steps, in order, that I follow when "something does not work". Write them in my own words, for MY project, naming the exact tools.

1. YOUR ANSWER HERE
2. YOUR ANSWER HERE
3. YOUR ANSWER HERE
4. YOUR ANSWER HERE
5. YOUR ANSWER HERE

- **Which single check splits the problem in half, and why:** YOUR ANSWER HERE

```text
(the terminal line from console.log(req.body) in my POST route, before I removed it)
```

### 6.5 Bug log

> At least one real bug that you did not plan, found while testing. Write "none" only if you truly found none, and say how you looked.

| #   | What I saw | Layer | How I isolated it | Cause | Fix |
| --- | ---------- | ----- | ----------------- | ----- | --- |
| 1   |            |       |                   |       |     |

### 6.6 My Milestone 1 success criteria, re-checked

| Success criterion (copy from Milestone 1) | Met? | Evidence (a number, a time, a status code, a Console or SQL line) |
| ----------------------------------------- | ---- | ----------------------------------------------------------------- |
| 1.                                        |      |                                                                   |
| 2.                                        |      |                                                                   |
| 3.                                        |      |                                                                   |

### 6.7 Quality re-check

- [ ] The live-region attributes from Milestone 2 are still in place (`aria-live` on the status, count, no-match and tally lines; `role="alert"` on the form message)
- [ ] A refusal that comes from the server is shown in the form message line
- [ ] Both pages still have a `<noscript>` message
- [ ] No sideways page scroll at 375px
- [ ] No red messages in the browser Console during normal use
- [ ] Both pages validate (HTML)

```text
(the browser code scan from step 6.7: every command should print nothing)
```

```text
(the server code scan from step 6.7: every command should print nothing)
```

- **375px:** YOUR ANSWER HERE
- **800px:** YOUR ANSWER HERE
- **1280px:** YOUR ANSWER HERE

> Embed your screenshots: `screenshots/final/home-validation.png`, `screenshots/final/core-validation.png`.

YOUR ANSWER HERE

---

## Part 7: Deploy and Verify (Outcome 11)

### 7.1 Checks before the final deploy

```text
(PORT=4000 npm start   or the Windows form: the line that proves the server still listens on the port from the environment)
```

```text
(npm ls --depth=0)
```

| Check                                                          | Done? | Evidence |
| -------------------------------------------------------------- | ----- | -------- |
| The port comes from `process.env.PORT`, with a fallback        |       |          |
| Every secret has a name in `.env.example`, and no value in Git |       |          |
| `package.json` lists every package, and `npm start` works      |       |          |
| No `localhost` address in any file the browser loads           |       |          |

### 7.2 Production database is up to date

- **Did schema.sql change after 4.9? What did I run, and what does SELECT count(\*) show now:** YOUR ANSWER HERE

### 7.3 The web service shows the finished project

| Setting                                       | My value |
| --------------------------------------------- | -------- |
| Repository and branch                         |          |
| Build command                                 |          |
| Start command                                 |          |
| Environment variable names (never the values) |          |

- **Live address:** https://...
- **The deploy that started when I merged the Connect Pull Request: did it finish without errors:** YOUR ANSWER HERE

### 7.4 Verified live

```text
(curl -i of the live GET: status and the first line of the body)
```

```text
(curl -i of a live POST, then a live DELETE of that same item)
```

- **What I did in the browser on the live site (load, search, add, remove, reload), and what I saw:** YOUR ANSWER HERE
- **The log line on the Render dashboard for my own request (copy the line):** YOUR ANSWER HERE

> Screenshots: `screenshots/final/live-home-1280.png`, `screenshots/final/live-core-375.png`, `screenshots/final/live-core-1280.png`, `screenshots/final/render-log.png`.

### 7.5 Cold start and failures

- **How many seconds the first request took after the service had been idle:** YOUR ANSWER HERE
- **Any deployment failure I met (build failure, crash on start, 502 or 503), what the log said, and how I fixed it. Write "none" and say how you checked if you had none:** YOUR ANSWER HERE

### 7.6 Plan B (only if something did not work)

> Fill this in only after one honest, documented attempt. Do not leave it to the last hour.

- **Which Plan B I used (B-1 another hosted PostgreSQL, B-2 no database, B-3 live site not working), or "none":** YOUR ANSWER HERE

- **What I tried, in order:** YOUR ANSWER HERE
- **The exact error from the deploy log:** YOUR ANSWER HERE
- **What I will show instead in the showcase:** YOUR ANSWER HERE

---

## Part 8: Document and Ship (Outcome 12)

### 8.1 README

- **README link:** https://github.com/...
- **Proof that the "Running Locally" steps work from a clean clone (what I ran and what I saw):** YOUR ANSWER HERE

### 8.2 Future Work as issues

> At least three open issues, one for each item in the README's Future Work list. Say what already exists in the project to build on.

| Issue | Title | Which bucket from Milestone 1 (Should, Could or Won't) | What already exists to build on |
| ----- | ----- | ------------------------------------------------------ | ------------------------------- |
|       |       |                                                        |                                 |
|       |       |                                                        |                                 |
|       |       |                                                        |                                 |

### 8.3 Screenshots

> Saved in `screenshots/final/` and embedded in my README. Tick each one. No secret may be visible in any of them.

- [ ] `live-home-1280.png`
- [ ] `live-core-1280.png`
- [ ] `live-core-375.png`
- [ ] `network-post-201.png` (the request, its payload and the 201 answer)
- [ ] `render-log.png`
- [ ] `db-select.png` (a SELECT of my table)
- [ ] `home-validation.png` and `core-validation.png`

### 8.4 Pull Requests, issues and release

**Issue Server (closed):** https://github.com/...
**Issue Database (closed):** https://github.com/...
**Issue Connect (closed):** https://github.com/...
**Issue Deploy (closed, live URL in the comment):** https://github.com/...
**Issue Docs (closed):** https://github.com/...
**Merged Pull Request, Server:** https://github.com/...
**Merged Pull Request, Database:** https://github.com/...
**Merged Pull Request, Connect:** https://github.com/...
**Merged Pull Request, Deploy:** https://github.com/...
**Merged Pull Request, Docs:** https://github.com/...
**Release v1.0.0:** https://github.com/...

### 8.5 History and safety

```text
(git log v0.2.0..HEAD --oneline | wc -l)
```

```text
(git log v0.2.0..HEAD --format='%ad' --date=short | sort -u | wc -l)
```

```text
(git tag)
```

```text
(git branch -a)
```

```text
(git ls-files | grep -E "^\.env$|node_modules"   must print nothing)
```

```text
(git log --all -p | grep -nE "postgres(ql)?://"   every line must be a fake example such as USER:PASSWORD)
```

```text
(git log --oneline --graph --all | head -30)
```

---

## Part 9: The Showcase (Outcome 12)

### 9.1 My showcase time

- **When I present in class (date and time):** YOUR ANSWER HERE
- **What I will bring and set up before my turn:** YOUR ANSWER HERE

### 9.2 My script

> What I will say and click in each section. Short notes, not sentences to read. The minutes add up to 20 to 30 in total.

| Section                           | Minutes | What I will say and show |
| --------------------------------- | ------- | ------------------------ |
| 1. Opening                        | 1       |                          |
| 2. Live demo                      | 5       |                          |
| 3. One action through every layer | 4       |                          |
| 4. Code review                    | 7       |                          |
| 5. A bug found out loud           | 2       |                          |
| 6. Deployment                     | 2       |                          |
| 7. Future Work and limits         | 2       |                          |
| 8. Questions                      | 3 to 5  |                          |

- **My one-sentence problem statement:** YOUR ANSWER HERE
- **The files I will open in the code review, in order, and the one point I will make about each:** YOUR ANSWER HERE
- **The bug I will find out loud, and how I will isolate it:** YOUR ANSWER HERE

### 9.3 Ready checks

- [ ] The live site is awake (I opened it 5 minutes before)
- [ ] My tabs are ready: live page, Network panel, VS Code files, Render dashboard, SQL tool
- [ ] No secret value will appear on screen (I checked my `.env`, the Render environment panel and my terminal history)
- [ ] My database holds clean demo data
- [ ] I have a plan if the live site is down (run it locally and say so calmly)
- [ ] I have my laptop, my charger and a way to connect to the classroom screen

### 9.4 Rehearsal

- **Total time of my full run-through:** YOUR ANSWER HERE
- **What I cut or changed after the rehearsal:** YOUR ANSWER HERE

### 9.5 Where the Outcomes show

> One line each. This is also the table in your README. Add a line at the end of each Part (the guide reminds you), and finish Outcomes 1 to 6 here.

| Outcome | One line I will say about where it shows in my project |
| ------- | ------------------------------------------------------ |
| 1       |                                                        |
| 2       |                                                        |
| 3       |                                                        |
| 4       |                                                        |
| 5       |                                                        |
| 6       |                                                        |
| 7       |                                                        |
| 8       |                                                        |
| 9       |                                                        |
| 10      |                                                        |
| 11      |                                                        |
| 12      |                                                        |

---

## Part 10: Reflection

> Two to four sentences each, about your own project.

1. **Runtime:** YOUR ANSWER HERE
2. **Server and browser:** YOUR ANSWER HERE
3. **Database:** YOUR ANSWER HERE
4. **Integration:** YOUR ANSWER HERE
5. **Deployment:** YOUR ANSWER HERE
6. **Plan against result:** YOUR ANSWER HERE
7. **What next:** YOUR ANSWER HERE
8. **Tools (including any AI tool, and what I did myself):** YOUR ANSWER HERE

### Self-assessment

| Area                            | Points | My score | One line of justification |
| ------------------------------- | ------ | -------- | ------------------------- |
| Plan, API spec and data model   | 8      |          |                           |
| Node project and Express server | 15     |          |                           |
| Database and persistence        | 12     |          |                           |
| Connecting the front end        | 10     |          |                           |
| Testing and debugging           | 10     |          |                           |
| Deployment                      | 10     |          |                           |
| Git, GitHub and README          | 10     |          |                           |
| Reflection and completeness     | 5      |          |                           |
| Showcase                        | 20     |          |                           |

## Bonus (optional)

- **Level up (+3 for the first, +2 for a second):** which one, the code, and a proof: YOUR ANSWER HERE
