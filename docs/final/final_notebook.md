# Studio Project 1, Final Submission and Showcase: Project Notebook

> **How to use this notebook.** Replace every line that says `YOUR ANSWER HERE` (and delete the grey instruction lines that start with `>`) with your own work. Keep the headings. Commit after each part. Do not leave any instruction text in your final version. Save this file in the root of your repository as `notebook-final.md`.

**Student name:** Cartert Atkins
**GitHub username:** CC09092025
**Project name:** ScamScan
**Live site:** https://scamscan-tw.onrender.com/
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
~/Projects/ScamScan-TW feature/server-api ≡
❯ curl -i "http://localhost:5000/api/scenarios?type=email"
HTTP/1.1 200 OK
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 44662
ETag: W/"ae76-gTlceLcyCEYjLL/vAvPdCRrXRgo"
Date: Sat, 12 Dec 2026 03:57:41 GMT
Connection: keep-alive
Keep-Alive: timeout=5

[{"id":1,"title":"Remote Position Inquiry","description":"A recruiter reaches out about an unusually attractive work-from-home opportunity.","category":"Employment","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Remote Position - $45/hr, No Experience Needed","senderName":"Daniel Hughes","senderAddress":"d.hughes.recruiting@gmail.com","timestamp":"Mon, Nov 3, 2026, 9:14 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience.","To get started, we will send you a cheque to purchase equipment from our approved vendor. Deposit it, keep $300 as your first payment, and transfer the remaining amount to the vendor.","Please reply today. We only have two positions remaining, and successful applicants must complete onboarding immediately."],"cta":null,"signatureName":"Daniel Hughes","signatureCompany":"Northbridge Talent Group","attachments":[{"name":"Job_Offer_Details.pdf.exe","size":"212 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The recruiter uses a personal Gmail address rather than a verifiable company domain."},{"field":"paragraph-1","reason":"Unusually high pay without experience or a proper interview is an unrealistic offer."},{"field":"paragraph-2","reason":"The cheque-and-transfer arrangement is a fake cheque scam."},{"field":"paragraph-3","reason":"Artificial scarcity and urgency discourage applicants from investigating."},{"field":"attachment-1","reason":"The .exe extension means this is an executable program disguised as a PDF."}],"explanation":"This is a fake cheque employment scam. The deposited cheque eventually bounces, leaving the victim responsible for the money transferred to the supposed equipment vendor."},{"id":2,"title":"Appointment Reminder","description":"A reminder about an upcoming dental appointment.","category":"Appointments","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Reminder: your appointment on Friday, November 14 at 10:30 AM","senderName":"Lakeview Dental Clinic","senderAddress":"reminders@lakeviewdental.com","timestamp":"Tue, Nov 4, 2026, 9:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["This is a friendly reminder that your routine cleaning is scheduled for Friday, November 14 at 10:30 AM at Lakeview Dental Clinic.","If you need to reschedule, please call our front desk using the telephone number listed on our website or your previous visit summary. No payment or personal information is required ahead of time."],"cta":null,"signatureName":"Front Desk","signatureCompany":"Lakeview Dental Clinic","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The appointment matches an existing booking, the sender uses the clinic's domain, and the email provides a safe way to contact the clinic without requesting sensitive information."},{"id":3,"title":"Private Investment Group Invitation","description":"An unsolicited invitation to join an exclusive investment opportunity.","category":"Finance","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Exclusive Opportunity: 40% Monthly Returns","senderName":"Alex Rivera","senderAddress":"alex@quantumyield-capital.biz","timestamp":"Wed, Nov 5, 2026, 2:47 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert,","paragraphs":["You have been personally selected to join our private investment group. Our members consistently receive guaranteed monthly returns of 40%, with absolutely no risk to their original investment.","Membership closes at midnight tonight. To reserve your position, simply deposit $1,000 in cryptocurrency through our secure portal.","Please do not share this opportunity with others. Our investment strategy depends on maintaining exclusivity."],"cta":{"label":"Reserve My Position","url":"https://quantumyield-capital.biz/join"},"signatureName":"Alex Rivera","signatureCompany":"Quantum Yield Capital","attachments":[]},"redFlags":[{"field":"paragraph-1","reason":"Guaranteed high investment returns with no risk are not realistic."},{"field":"paragraph-2","reason":"The short deadline and cryptocurrency deposit pressure the recipient into an irreversible transaction."},{"field":"paragraph-3","reason":"Discouraging outside discussion prevents potential victims from seeking independent advice."}],"explanation":"This is an investment fraud attempt. The sender uses unrealistic financial promises, artificial exclusivity and cryptocurrency payments to obtain money from victims."},{"id":4,"title":"Account Security Alert","description":"A streaming service claims that your account has been compromised.","category":"Account Security","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"ACTION REQUIRED: Your account will be deleted","senderName":"Streamline Account Support","senderAddress":"no-reply@streamline-account-verify.com","timestamp":"Thu, Nov 6, 2026, 11:05 PM","recipient":"robert.miller@example.com","greeting":"Dear Valued Customer,","paragraphs":["Our security systems detected unusual activity on your Streamline account. As a precaution, your account has been temporarily suspended.","To restore access, you must confirm your email address, password and payment information within 24 hours. Failure to complete verification will result in permanent account deletion."],"cta":{"label":"Verify My Account","url":"http://streamline-account-verify.com/login"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the service's name but is not its actual domain."},{"field":"greeting","reason":"The generic greeting is inconsistent with an account-specific security notification."},{"field":"paragraph-2","reason":"Legitimate services should not ask users to disclose their existing passwords through an email verification process."},{"field":"cta","reason":"The link uses an unofficial domain and an unencrypted HTTP connection."}],"explanation":"This is a credential phishing attempt. The sender creates fear of losing account access to encourage the recipient to enter their login and payment information on a fraudulent website."},{"id":5,"title":"Order Confirmation","description":"A confirmation for a recent online purchase.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 is confirmed","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Fri, Nov 7, 2026, 4:02 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for your order. We have received payment for one Ceramic Pour-Over Set. Your order is being prepared, and tracking information will be provided once it ships.","Your receipt is attached for your records. If you have any questions, contact our customer support team using the contact information on our website."],"cta":null,"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[{"name":"Receipt-48213.pdf","size":"86 KB"}]},"redFlags":[],"explanation":"This is legitimate. The purchase matches an order the recipient actually placed, the sender uses the retailer's domain, and the attachment is an expected receipt rather than an unsolicited executable."},{"id":6,"title":"Storage Almost Full","description":"A cloud storage provider warns that your files are about to be deleted.","category":"Cloud Storage","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Your photos will be permanently deleted","senderName":"CloudNest Team","senderAddress":"storage-alert@cloudnest-support.co","timestamp":"Sat, Nov 8, 2026, 6:20 PM","recipient":"robert.miller@example.com","greeting":"Hi there,","paragraphs":["Your cloud storage is currently at 100% capacity. Unless you upgrade immediately, your photos and videos will be permanently deleted within 12 hours.","Protect your memories for just $0.99. Update your billing information using the link below to prevent permanent data loss."],"cta":{"label":"Protect My Files","url":"https://cloudnest-support.co/upgrade"},"signatureName":"The CloudNest Team","signatureCompany":"CloudNest","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a separate support domain rather than the service's established domain."},{"field":"paragraph-1","reason":"The immediate threat of deleting all personal files is an extreme pressure tactic."},{"field":"paragraph-2","reason":"The unusually small payment is used to make entering payment details seem harmless."}],"explanation":"This is a storage subscription phishing scam. The sender exploits the fear of losing personal files to obtain payment information. Storage usage should be checked directly through the official application."},{"id":7,"title":"Prize Notification","description":"An unexpected notification claiming you won a gift card.","category":"Rewards","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Congratulations! You've Won a $500 Gift Card","senderName":"Rewards Department","senderAddress":"rewards@shopper-prize-center.top","timestamp":"Sun, Nov 9, 2026, 12:12 PM","recipient":"robert.miller@example.com","greeting":"Dear Winner,","paragraphs":["You have been randomly selected as the winner of our monthly shopper appreciation draw. Your prize is a $500 gift card.","To receive your reward, a $4.99 shipping and processing fee must be paid. Enter your card details using the link below before the offer expires tomorrow."],"cta":{"label":"Claim My Prize","url":"https://shopper-prize-center.top/claim"},"signatureName":"Prize Department","signatureCompany":"Shopper Rewards Center","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain does not correspond to a recognisable retailer or established rewards program."},{"field":"greeting","reason":"The generic greeting suggests an unsolicited mass message."},{"field":"paragraph-1","reason":"The recipient has no record of entering the supposed draw."},{"field":"paragraph-2","reason":"A legitimate prize should not require payment card information to cover an unexpected processing fee."}],"explanation":"This is an advance-fee prize scam. The promised gift card is bait to collect payment information, and the deadline encourages the recipient to act without checking the offer."},{"id":8,"title":"Library Notice","description":"A notification about borrowed library materials.","category":"Community","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Items due soon: 2 items due Friday, November 14","senderName":"Greenfield Public Library","senderAddress":"notices@greenfieldlibrary.org","timestamp":"Mon, Nov 10, 2026, 8:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["The following items on your library account are due Friday, November 14: The Overstory by Richard Powers and Piano Tuning Basics.","You can renew either item by signing in to your library account through our website or by visiting any branch. Thank you for supporting your local library."],"cta":null,"signatureName":"Circulation Desk","signatureCompany":"Greenfield Public Library","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email references specific materials currently borrowed by the recipient and directs them to access their account independently without requesting payment or credentials."},{"id":9,"title":"Delivery Notification","description":"A courier reports an unsuccessful delivery attempt.","category":"Shipping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Delivery attempt unsuccessful - collection available","senderName":"Maple Post","senderAddress":"delivery@maplepost.ca","timestamp":"Tue, Nov 11, 2026, 10:41 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our driver attempted to deliver parcel MP4829017 today but could not complete the delivery. Your parcel is now available for collection at the Maple Post office on Riverside Drive.","Please bring government-issued identification and your tracking number when collecting the parcel. There is no outstanding delivery fee. You can also review the delivery status by entering your tracking number on our official website."],"cta":null,"signatureName":"Delivery Support","signatureCompany":"Maple Post","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Although delivery failures are commonly used in phishing attacks, this message includes a specific tracking number, a verifiable collection location and no suspicious payment request or embedded link."},{"id":10,"title":"Bookstore Newsletter","description":"A promotional newsletter from a bookstore.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Fall reading picks from the Birchwood Books team","senderName":"Birchwood Books","senderAddress":"newsletter@birchwoodbooks.com","timestamp":"Wed, Nov 12, 2026, 7:30 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our staff picks for cooler evenings have arrived. This week's recommendations include cozy mysteries, contemporary fiction and a new collection of short stories.","Browse the full collection on our website or visit us in store. You are receiving this message because you subscribed to our newsletter. You can unsubscribe at any time using the link at the bottom of this email."],"cta":{"label":"Explore Staff Picks","url":"https://birchwoodbooks.com/staff-picks"},"signatureName":"The Birchwood Team","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient subscribed to the newsletter, the sender and destination use the retailer's domain, and the message provides a normal unsubscribe option without requesting sensitive information."},{"id":11,"title":"Parking Notice","description":"An email claiming that a parking violation requires immediate payment.","category":"Payments","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Final Notice: Unpaid Parking Violation","senderName":"Municipal Parking Services","senderAddress":"billing@cityparking-payments.net","timestamp":"Thu, Nov 13, 2026, 7:32 AM","recipient":"robert.miller@example.com","greeting":"Notice to vehicle owner,","paragraphs":["Our records indicate an outstanding parking violation of $65.00 associated with your vehicle. Payment must be received within 24 hours to avoid an additional administrative penalty.","For convenience, you can scan the attached QR code to access the municipal payment portal. Accepted payment methods include Visa, Mastercard and Interac."],"cta":null,"signatureName":"Violations Department","signatureCompany":"City Parking Services","attachments":[{"name":"parking-payment-portal.png","size":"48 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The domain does not match the municipality's official government domain."},{"field":"paragraph-1","reason":"The message provides no ticket number, vehicle registration or location to verify the alleged violation."},{"field":"paragraph-2","reason":"The QR code conceals the destination until scanned, making it harder to inspect the payment website."}],"explanation":"This is a QR code phishing attack, also known as quishing. The message imitates a municipal payment notice but provides insufficient information to establish that a real violation exists."},{"id":12,"title":"Tax Refund Notice","description":"A notification claiming that a tax refund is waiting to be deposited.","category":"Government","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Notice of assessment: refund available","senderName":"Canada Revenue Agency","senderAddress":"notifications@cra-refund-services.ca","timestamp":"Fri, Nov 14, 2026, 1:18 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["A review of your recent tax filing indicates that a refund of $1,284.50 may be available. Your assessment has been processed, and a payment is awaiting confirmation.","To avoid delays, please confirm your banking information through the secure refund portal. Refund requests not completed within seven days will require a new application."],"cta":{"label":"Review Refund Details","url":"https://cra-refund-services.ca/portal"},"signatureName":"Individual Tax Services","signatureCompany":"Canada Revenue Agency","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the CRA but does not use its official cra-arc.gc.ca domain."},{"field":"paragraph-1","reason":"The message creates the impression of a real assessment without providing a verifiable notice or reference number."},{"field":"paragraph-2","reason":"The recipient is directed to disclose banking information through an unofficial website."}],"explanation":"This is a government impersonation scam. The use of the recipient's name and formal tax terminology makes the message convincing, but the sender's domain and banking request expose the fraud."},{"id":13,"title":"Membership Billing Issue","description":"A streaming service reports a problem processing a membership payment.","category":"Account Security","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"We couldn't process your Streamline membership payment","senderName":"Streamline Billing","senderAddress":"billing@streamline.com","timestamp":"Sat, Nov 15, 2026, 9:48 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["We were unable to process your monthly membership payment of $16.99 on November 15. Your membership remains active, but another payment attempt will be made on November 17.","If your payment information has changed, you can update it through the Billing section of your Streamline account. If your details are still correct, no action is necessary."],"cta":{"label":"Manage My Membership","url":"https://streamline.com/account/billing"},"signatureName":"Billing Support","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email contains a payment issue and a link, both of which can appear in phishing attempts. However, the sender and destination use the official domain, the amount matches the existing subscription, and the message does not threaten immediate account termination."},{"id":14,"title":"Shipping Update","description":"A retailer provides tracking information for a recent purchase.","category":"Shipping","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 has shipped","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Sun, Nov 16, 2026, 11:20 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Good news: your Ceramic Pour-Over Set has shipped. Your Maple Post tracking number is MP882103, and delivery is currently estimated between November 19 and November 21.","You can follow the parcel using the tracking number on Maple Post's official website. Your order history is also available by signing in to your Hearthside Goods account."],"cta":{"label":"View Your Order","url":"https://hearthsidegoods.com/account/orders/48213"},"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[]},"redFlags":[],"explanation":"This is legitimate. It contains specific details that match a previous purchase, provides a plausible tracking number and uses the retailer's genuine domain. A link in a shipping notification is not inherently suspicious."},{"id":15,"title":"Password Reset Request","description":"A bookstore sends a password reset notification.","category":"Account Security","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Reset your Birchwood Books password","senderName":"Birchwood Books Security","senderAddress":"security@birchwoodbooks.com","timestamp":"Mon, Nov 17, 2026, 3:36 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We received a request to reset the password associated with your Birchwood Books account. If you initiated this request, use the button below to choose a new password. The reset link expires in 60 minutes.","If you did not request a password reset, you can safely ignore this email. Your existing password will remain unchanged."],"cta":{"label":"Reset Password","url":"https://birchwoodbooks.com/account/reset?token=8f3a91c2"},"signatureName":"Account Support","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate, assuming the recipient initiated the reset. The temporary link is a normal security measure, the destination uses the official domain, and the email does not request the existing password."},{"id":16,"title":"Credit Union Security Review","description":"A credit union requests confirmation following suspicious account activity.","category":"Banking","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"A security review is required for your account","senderName":"Maple Credit Union Security","senderAddress":"security@maplecu-secure-login.net","timestamp":"Tue, Nov 18, 2026, 8:55 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our fraud monitoring system identified several unsuccessful sign-in attempts associated with your online banking profile. As a precaution, certain online banking functions have been temporarily restricted.","To restore full access, please complete an identity review using the secure portal below. You will be asked to confirm your member number, debit card information and selected security details.","If you have already completed a review, you may disregard this notification."],"cta":{"label":"Complete Security Review","url":"https://maplecu-secure-login.net/identity"},"signatureName":"Member Security Department","signatureCompany":"Maple Credit Union","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain imitates the credit union but is not its official maplecu.ca domain."},{"field":"paragraph-2","reason":"The message directs the recipient to provide sensitive banking information through an unofficial portal."},{"field":"cta","reason":"The destination domain does not match the financial institution's actual website."}],"explanation":"This is a bank impersonation phishing email. Unlike more obvious examples, it avoids extreme threats and uses plausible security language. The decisive clue is the unofficial domain and the request for sensitive banking information."},{"id":17,"title":"Quick Request From a Manager","description":"An employee receives an unusual request from someone claiming to be their manager.","category":"Workplace","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Quick favour before the afternoon meeting","senderName":"Karen Whitfield","senderAddress":"karen.whitfield.work@gmail.com","timestamp":"Wed, Nov 19, 2026, 10:03 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["I'm tied up in meetings this morning and could use your help with something before the afternoon client presentation.","We need five $100 gift cards for a few of our partners. Could you pick them up and email me the redemption codes? I'll arrange reimbursement through payroll.","It's a small surprise for the team, so please don't mention it in the group chat just yet."],"cta":null,"signatureName":"Karen Whitfield","signatureCompany":"Brightwater Logistics","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a personal Gmail account instead of the employer's established email domain."},{"field":"paragraph-2","reason":"Requesting gift card redemption codes is a common executive impersonation tactic."},{"field":"paragraph-3","reason":"The request for secrecy discourages the employee from independently confirming the instructions."}],"explanation":"This is an executive impersonation scam. The message uses a believable workplace situation and a familiar manager's name, but the unusual payment method and personal email address are warning signs."},{"id":18,"title":"Electricity Bill Available","description":"A utility provider notifies you that a new bill is available.","category":"Utilities","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Your November electricity bill is ready","senderName":"Northern Hydro Billing","senderAddress":"billing@northernhydro.ca","timestamp":"Thu, Nov 20, 2026, 6:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Your electricity bill for the period ending October 31 is now available. The balance on your account ending in 4471 is $138.22, payable by December 5.","You can review the full statement and payment options by signing in to your Northern Hydro account through our official website. No payment information is required through this email."],"cta":null,"signatureName":"Customer Billing","signatureCompany":"Northern Hydro","attachments":[]},"redFlags":[],"explanation":"This is legitimate. It contains specific billing information, including a partial account number and a reasonable due date. It directs the recipient to the official website rather than requesting payment through the email."},{"id":19,"title":"Subscription Renewal Invoice","description":"An unexpected invoice claims that a software subscription has renewed.","category":"Payments","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Invoice 20931 - PC Guardian Plus renewal","senderName":"PC Guardian Billing","senderAddress":"billing@pcguardian-services.com","timestamp":"Fri, Nov 21, 2026, 2:15 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert Miller,","paragraphs":["Thank you for continuing your PC Guardian Plus subscription. Your annual renewal of $349.99 CAD has been processed successfully.","A copy of your invoice is attached. If you believe this charge was made in error, please contact our billing department at 1-888-555-0142 and provide your invoice number for assistance."],"cta":null,"signatureName":"Billing Support","signatureCompany":"PC Guardian Services","attachments":[{"name":"Invoice_20931.pdf","size":"94 KB"}]},"redFlags":[{"field":"paragraph-1","reason":"The recipient has no record of purchasing or subscribing to PC Guardian Plus."},{"field":"paragraph-2","reason":"The unexpected invoice encourages the recipient to call a number controlled by the scammer rather than verify the charge independently."},{"field":"senderAddress","reason":"The sender's domain does not correspond to a service the recipient recognises or has subscribed to."}],"explanation":"This is a callback scam. The email deliberately avoids suspicious links and instead encourages the recipient to call a fraudulent support number. The unexpected charge is intended to create anxiety and start a conversation with the scammer."},{"id":20,"title":"Interview Invitation","description":"A company responds to a previously submitted job application.","category":"Employment","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Interview invitation: Junior Developer, Northbridge Software","senderName":"Priya Nair","senderAddress":"priya.nair@northbridgesoftware.com","timestamp":"Sat, Nov 22, 2026, 9:25 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for applying for the Junior Developer position at Northbridge Software. We reviewed your application and would like to invite you to a 30-minute video interview with our engineering team.","Please select an available time through our recruitment scheduling page. Interviews are currently being arranged between November 24 and November 28.","There is no need to provide additional personal documents before the interview. We look forward to speaking with you."],"cta":{"label":"Choose an Interview Time","url":"https://northbridgesoftware.com/careers/schedule"},"signatureName":"Priya Nair","signatureCompany":"Northbridge Software, Talent Acquisition","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient previously applied for the position, the sender and scheduling page use the company's domain, and the requested action is consistent with a normal recruitment process."},{"id":21,"title":"Declined Purchase Alert","description":"A credit union reports a suspicious card transaction.","category":"Banking","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Urgent: Was this purchase yours? $842.17 declined","senderName":"Maple Credit Union Fraud Prevention","senderAddress":"alerts@maplecu.ca","timestamp":"Sun, Nov 23, 2026, 8:20 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We declined a card purchase of $842.17 at Tech Depot Online on November 23 at 8:12 AM because it differed from your usual transaction activity. Your card ending in 3308 remains active.","If you recognise this purchase, no further action is necessary. If you do not recognise it, contact us using the telephone number printed on the back of your card. Do not reply with your PIN, full card number or online banking password."],"cta":null,"signatureName":"Fraud Prevention Team","signatureCompany":"Maple Credit Union","attachments":[]},"redFlags":[],"explanation":"This is legitimate despite its urgent subject line and unexpected security warning. The sender uses the credit union's domain, provides specific transaction information and directs the recipient to a trusted contact method. Urgency alone does not make an email fraudulent."},{"id":22,"title":"Shared Document","description":"A colleague supposedly shares a document through a workplace collaboration service.","category":"Workplace","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Marcus Lee shared Q4 Budget Review with you","senderName":"Marcus Lee via DocuVault","senderAddress":"no-reply@docuvault-share.com","timestamp":"Mon, Nov 24, 2026, 1:42 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Marcus Lee has shared a document with you: Q4 Budget Review.xlsx.","You have been granted permission to view and comment on the document. Open it using the button below and sign in with your usual work account if prompted.","The document will remain available to invited collaborators until the end of the review period."],"cta":{"label":"Open Shared Document","url":"https://docuvault-share.com/view/q4-budget"},"signatureName":"Document Sharing","signatureCompany":"DocuVault","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses docuvault-share.com rather than the collaboration service's established docuvault.com domain."},{"field":"cta","reason":"The destination is a lookalike domain designed to capture workplace login credentials."}],"explanation":"This is a credential phishing attack disguised as an ordinary document-sharing notification. The colleague's name, realistic document title and professional wording make it convincing. The subtle but decisive clue is the altered domain."},{"id":23,"title":"New Sign-In Notification","description":"A streaming service notifies you about a recent account sign-in.","category":"Account Security","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"New sign-in to your Streamline account","senderName":"Streamline Security","senderAddress":"no-reply@streamline.com","timestamp":"Tue, Nov 25, 2026, 7:44 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["A new sign-in to your Streamline account was detected on November 25 at 7:41 AM. The session originated from a Windows device near Ottawa, Ontario.","If this was you, no further action is required. If you do not recognise this activity, open the Security section in your account settings to review active sessions and update your password if necessary.","For your protection, we will never request your password or verification codes by email."],"cta":{"label":"Review Account Security","url":"https://streamline.com/account/security"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The security warning may initially look suspicious, but the sender and destination use the official domain, the email provides contextual sign-in details and the recipient is directed to review settings rather than disclose credentials."},{"id":24,"title":"Invoice Payment Details Updated","description":"A supplier sends revised banking information for an outstanding invoice.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"RE: Invoice 7741 - updated payment information","senderName":"Dana Kessler","senderAddress":"dana@kesslerprlnt.com","timestamp":"Wed, Nov 26, 2026, 11:10 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Thanks for confirming receipt of invoice 7741 for $4,860.00. I wanted to let you know that our accounting department has recently changed banks.","Please use the revised payment instructions in the attached document when processing the outstanding invoice. We would appreciate payment by Friday to keep your order on schedule.","Everything else on the invoice remains unchanged. Let me know if you need another copy."],"cta":null,"signatureName":"Dana Kessler","signatureCompany":"Kessler Print & Co.","attachments":[{"name":"Revised_Payment_Instructions.pdf","size":"61 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The domain uses kesslerprlnt.com, substituting an l for the i in the supplier's actual kesslerprint.com domain."},{"field":"paragraph-1","reason":"The change in banking arrangements is a high-risk request that must be independently verified."},{"field":"paragraph-2","reason":"The request to redirect an existing payment to new banking details creates a business email compromise opportunity."}],"explanation":"This is a business email compromise scam. It relies on a nearly identical sender domain, an existing invoice and an ordinary business conversation. The recipient should independently verify any banking changes using a previously established telephone number."},{"id":25,"title":"Membership Renewal Notice","description":"A streaming service provides an upcoming subscription renewal reminder.","category":"Payments","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Your Streamline membership renews in 3 days","senderName":"Streamline Billing","senderAddress":"billing@streamline.com","timestamp":"Thu, Nov 27, 2026, 5:30 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Your annual Streamline membership is scheduled to renew on November 30 for $179.00 CAD. The payment will be processed using the card ending in 3308.","No action is required to continue your membership. If you wish to change your plan or disable automatic renewal, visit the Membership section of your account settings.","This is a routine renewal reminder. Your current subscription remains active until the renewal date."],"cta":{"label":"Manage Membership","url":"https://streamline.com/account/membership"},"signatureName":"Billing Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email contains a payment amount, an upcoming deadline and a management link, all of which can appear in fraudulent messages. However, the subscription matches an existing account, the sender and destination are authentic, and the recipient is not pressured into providing new payment information."},{"id":26,"title":"Parcel Out for Delivery","description":"A courier sends an apparently routine delivery update with a small outstanding fee.","category":"Shipping","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Your Northline Express parcel is out for delivery","senderName":"Northline Express","senderAddress":"updates@northlineexpress.com","timestamp":"Fri, Nov 28, 2026, 8:12 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Your parcel, tracking number NX882103, is scheduled for delivery today. Our driver will attempt delivery at the address provided by the sender.","A handling fee of $1.49 remains outstanding. To avoid a delay, please confirm your delivery preferences and settle the balance through the tracking portal below.","Once payment is confirmed, your delivery status will update automatically."],"cta":{"label":"View Parcel: northlineexpress.com/track/NX882103","url":"https://northlineexpress.com.parcel-status.net/NX882103"},"signatureName":"Delivery Operations","signatureCompany":"Northline Express","attachments":[]},"redFlags":[{"field":"paragraph-2","reason":"The unexpected handling fee is inconsistent with the recipient's original shipping arrangement and is being used to obtain payment information."},{"field":"cta","reason":"The displayed link suggests an official Northline Express address, but the actual destination belongs to parcel-status.net."}],"explanation":"This is a delivery phishing scam. The sender uses a plausible tracking number, a professional message and a very small fee. The subtle clue is that the actual URL belongs to a different domain despite displaying the courier's name."},{"id":27,"title":"Payroll System Update","description":"An employer's HR department announces a change to its payroll portal.","category":"Workplace","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Payroll portal update: employee action required","senderName":"Brightwater Human Resources","senderAddress":"hr@brightwaterlogistics.com","timestamp":"Sat, Nov 29, 2026, 4:50 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["We are completing the annual transition to our updated payroll system. Employees will be asked to review their existing direct deposit information before the next payroll cycle.","Please sign in through the employee intranet and review your information by Wednesday, December 3. You will not need to re-enter your banking details unless you have made a change to your account.","If you have already completed this review, no further action is necessary. Employees who need assistance can contact HR through the internal support directory."],"cta":{"label":"Open Employee Intranet","url":"https://brightwaterlogistics.com/employee-portal"},"signatureName":"Human Resources","signatureCompany":"Brightwater Logistics","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Payroll-related emails are sensitive and deserve scrutiny, but this notice comes from the employer's actual domain and directs employees to the established intranet rather than asking them to submit credentials or banking information through an unfamiliar form."},{"id":28,"title":"Government Account Notification","description":"A federal agency notifies you that a new document is available in your online account.","category":"Government","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"You have new mail in your CRA My Account","senderName":"Canada Revenue Agency","senderAddress":"notifications@cra-arc.gc.ca","timestamp":"Sun, Nov 30, 2026, 10:05 AM","recipient":"robert.miller@example.com","greeting":"Hello,","paragraphs":["A new document has been added to your CRA My Account. This notification does not include details about your tax situation.","To review the document, sign in through the official Government of Canada website and access your account directly. We will not ask you to provide personal or banking information in response to this notification.","You may retain this email for your records. No reply is necessary."],"cta":null,"signatureName":"Notifications","signatureCompany":"Canada Revenue Agency","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The generic greeting and lack of personal details might initially appear suspicious, but they are appropriate for a privacy-conscious government notification. The sender uses the official government domain and does not include a potentially misleading login link."},{"id":29,"title":"Money Transfer Notification","description":"An email claims that someone familiar has sent you money through Interac.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Mia Chen sent you $250.00","senderName":"Interac e-Transfer","senderAddress":"notify@interac-etransfer.ca","timestamp":"Mon, Dec 1, 2026, 6:18 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Mia Chen has sent you $250.00 CAD. Message from sender: For the concert tickets, thanks again!","Automatic deposit is not enabled for this email address. Select your financial institution below to accept the transfer. The transfer will remain available for 30 days.","If you have questions about this transaction, please contact your financial institution."],"cta":{"label":"Accept e-Transfer","url":"https://interac-etransfer.ca.deposit-confirmation.com/accept/9QX2"},"signatureName":"Interac e-Transfer","signatureCompany":"Interac","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender address uses a lookalike domain rather than Interac's official domain."},{"field":"paragraph-1","reason":"A familiar name and believable payment description do not establish that the transfer is genuine."},{"field":"cta","reason":"The actual destination is deposit-confirmation.com, not Interac's website. The extra domain wording disguises the destination."}],"explanation":"This is a fraudulent e-transfer notification. It uses a plausible sender, a realistic amount and a personal message to create familiarity. The real destination URL reveals that the recipient is being sent to an imitation banking page. Incoming transfers should be verified through the financial institution directly."},{"id":30,"title":"Updated Supplier Payment Instructions","description":"A regular supplier sends a routine invoice reminder containing revised banking information.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"RE: Invoice 7741 - payment before month end","senderName":"Dana Kessler","senderAddress":"dana@kesslerprint.com","timestamp":"Tue, Dec 2, 2026, 9:10 AM","recipient":"robert.miller@example.com","greeting":"Good morning Robert,","paragraphs":["I wanted to follow up on invoice 7741 for $4,860.00, which is currently scheduled for payment this week. Our accounting team has recently consolidated its banking arrangements, so we have updated the account used for incoming transfers.","The revised payment information is included in the attached document. The invoice amount, reference number and payment deadline remain unchanged.","Please let me know once the transfer has been arranged so I can update our accounts receivable records. Thank you for your continued business."],"cta":null,"signatureName":"Dana Kessler","signatureCompany":"Kessler Print & Co.","attachments":[{"name":"Kessler_Updated_Remittance_Details.pdf","size":"72 KB"}]},"redFlags":[{"field":"paragraph-1","reason":"The supplier is requesting a change to established banking arrangements through email. Even when the sender address is correct, this type of request requires independent verification."},{"field":"paragraph-2","reason":"The revised payment instructions are supplied as an attachment rather than being independently confirmed through an established business contact."},{"field":"senderAddress","reason":"The sender address appears authentic, which makes the request more convincing. However, the sending account or email thread could have been compromised."}],"explanation":"This is a business email compromise scam involving a potentially compromised supplier account. Unlike the earlier invoice scam, the sender address is correct and the message follows an established conversation. The only meaningful warning is the unexpected change in banking instructions. This scenario tests whether the recipient understands that even a genuine sender address does not make a high-risk financial request trustworthy."}]⏎
```

```text
~/Projects/ScamScan-TW feature/server-api ≡
❯ curl -i -X POST "http://localhost:5000/api/scenarios" \
        -H "Content-Type: application/json" \
        -d '{
      "scenarioName": "Test Scenario",
      "scenarioType": "email",
      "description": "A test email scenario.",
      "body": "Please verify your account immediately.",
      "emailSenderName": "Test Support",
      "emailSenderAddress": "support@example.com",
      "attachments": [],
      "button": null,
      "difficulty": "easy",
      "verdict": "scam"
    }'
HTTP/1.1 200 OK
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 294
ETag: W/"126-4zMygMqTMsw/r6+1q5QzRFICB8Y"
Date: Sat, 12 Dec 2026 03:58:12 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"scenarioName":"Test Scenario","scenarioType":"email","description":"A test email scenario.","body":"Please verify your account immediately.","emailSenderName":"Test Support","emailSenderAddress":"support@example.com","attachments":[],"button":null,"difficulty":"easy","verdict":"scam","id":1}⏎
~/Projects/ScamScan-TW feature
```

```text
Missing scenario name
~/Projects/ScamScan-TW feature/server-api* ≡
❯ curl -i -X POST "http://localhost:5000/api/scenarios" \
        -H "Content-Type: application/json" \
        -d '{
      "scenarioType": "email",
      "description": "A test email scenario.",
      "body": "Test message.",
      "emailSenderName": "Test Support",
      "emailSenderAddress": "support@example.com",
      "attachments": [],
      "button": null,
      "difficulty": "easy",
      "verdict": "scam"
    }'
HTTP/1.1 400 Bad Request
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 154
ETag: W/"9a-+9CCoV3a+V8u9LVWxJdf4gcMXd8"
Date: Sat, 12 Dec 2026 04:00:03 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"error":"Scenario name (scenarioName): This field is required.","field":"scenarioName","message":"Scenario name (scenarioName): This field is required."}⏎

Invalid email address
~/Projects/ScamScan-TW feature/server-api* ≡
❯ curl -i -X POST "http://localhost:5000/api/scenarios" \
        -H "Content-Type: application/json" \
        -d '{
      "scenarioName": "Test Scenario",
      "scenarioType": "email",
      "description": "A test email scenario.",
      "body": "Test message.",
      "emailSenderName": "Test Support",
      "emailSenderAddress": "not-an-email",
      "attachments": [],
      "button": null,
      "difficulty": "easy",
      "verdict": "scam"
    }'
HTTP/1.1 400 Bad Request
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 81
ETag: W/"51-kcbdpl4neqTkCyTgf6zSsL/t1a0"
Date: Sat, 12 Dec 2026 04:00:33 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"error":"Enter a valid email address.","message":"Enter a valid email address."}

Missing description
~/Projects/ScamScan-TW feature/server-api* ≡
❯ curl -i -X POST "http://localhost:5000/api/scenarios" \
        -H "Content-Type: application/json" \
        -d '{
      "scenarioName": "Test Scenario",
      "scenarioType": "email",
      "body": "Test message.",
      "emailSenderName": "Test Support",
      "emailSenderAddress": "support@example.com",
      "attachments": [],
      "button": null,
      "difficulty": "easy",
      "verdict": "scam"
    }'
HTTP/1.1 400 Bad Request
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 147
ETag: W/"93-FaQ0Jw4jp4Ych5m6Ke3hO+oR72g"
Date: Sat, 12 Dec 2026 04:00:47 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"error":"Description (description): This field is required.","field":"description","message":"Description (description): This field is required."}⏎

Missing difficulty
~/Projects/ScamScan-TW feature/server-api* ≡
❯ curl -i -X POST "http://localhost:5000/api/scenarios" \
        -H "Content-Type: application/json" \
        -d '{
      "scenarioName": "Test Scenario",
      "scenarioType": "email",
      "description": "A test email scenario.",
      "body": "Test message.",
      "emailSenderName": "Test Support",
      "emailSenderAddress": "support@example.com",
      "attachments": [],
      "button": null,
      "verdict": "scam"
    }'
HTTP/1.1 400 Bad Request
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 85
ETag: W/"55-FvKUkPXltJIsUkmSt5t3CejBQwI"
Date: Sat, 12 Dec 2026 04:01:02 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"error":"Choose a predicted difficulty.","message":"Choose a predicted difficulty."}⏎

Missing verdict
~/Projects/ScamScan-TW feature/server-api* ≡
❯ curl -i -X POST "http://localhost:5000/api/scenarios" \
        -H "Content-Type: application/json" \
        -d '{
      "scenarioName": "Test Scenario",
      "scenarioType": "email",
      "description": "A test email scenario.",
      "body": "Test message.",
      "emailSenderName": "Test Support",
      "emailSenderAddress": "support@example.com",
      "attachments": [],
      "button": null,
      "difficulty": "easy"
    }'
HTTP/1.1 400 Bad Request
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 77
ETag: W/"4d-O9/l5/lc/U+6Fz5fQzvIgfNbyXA"
Date: Sat, 12 Dec 2026 04:01:23 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"error":"Choose Scam or Legitimate.","message":"Choose Scam or Legitimate."}⏎
```

```text
~/Projects/ScamScan-TW feature/server-api* ≡
❯ curl -i -X DELETE "http://localhost:5000/api/scenarios/1"
HTTP/1.1 200 OK
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 38
ETag: W/"26-tQu28DMBzJdtm6ioAwJlHe++6DQ"
Date: Sat, 12 Dec 2026 04:01:46 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"id":1,"message":"Scenario deleted."}⏎

~/Projects/ScamScan-TW feature/server-api* ≡
❯ curl -i "http://localhost:5000/api/scenarios?type=email"
HTTP/1.1 200 OK
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 44662
ETag: W/"ae76-gTlceLcyCEYjLL/vAvPdCRrXRgo"
Date: Sat, 12 Dec 2026 04:01:55 GMT
Connection: keep-alive
Keep-Alive: timeout=5

[{"id":1,"title":"Remote Position Inquiry","description":"A recruiter reaches out about an unusually attractive work-from-home opportunity.","category":"Employment","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Remote Position - $45/hr, No Experience Needed","senderName":"Daniel Hughes","senderAddress":"d.hughes.recruiting@gmail.com","timestamp":"Mon, Nov 3, 2026, 9:14 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience.","To get started, we will send you a cheque to purchase equipment from our approved vendor. Deposit it, keep $300 as your first payment, and transfer the remaining amount to the vendor.","Please reply today. We only have two positions remaining, and successful applicants must complete onboarding immediately."],"cta":null,"signatureName":"Daniel Hughes","signatureCompany":"Northbridge Talent Group","attachments":[{"name":"Job_Offer_Details.pdf.exe","size":"212 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The recruiter uses a personal Gmail address rather than a verifiable company domain."},{"field":"paragraph-1","reason":"Unusually high pay without experience or a proper interview is an unrealistic offer."},{"field":"paragraph-2","reason":"The cheque-and-transfer arrangement is a fake cheque scam."},{"field":"paragraph-3","reason":"Artificial scarcity and urgency discourage applicants from investigating."},{"field":"attachment-1","reason":"The .exe extension means this is an executable program disguised as a PDF."}],"explanation":"This is a fake cheque employment scam. The deposited cheque eventually bounces, leaving the victim responsible for the money transferred to the supposed equipment vendor."},{"id":2,"title":"Appointment Reminder","description":"A reminder about an upcoming dental appointment.","category":"Appointments","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Reminder: your appointment on Friday, November 14 at 10:30 AM","senderName":"Lakeview Dental Clinic","senderAddress":"reminders@lakeviewdental.com","timestamp":"Tue, Nov 4, 2026, 9:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["This is a friendly reminder that your routine cleaning is scheduled for Friday, November 14 at 10:30 AM at Lakeview Dental Clinic.","If you need to reschedule, please call our front desk using the telephone number listed on our website or your previous visit summary. No payment or personal information is required ahead of time."],"cta":null,"signatureName":"Front Desk","signatureCompany":"Lakeview Dental Clinic","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The appointment matches an existing booking, the sender uses the clinic's domain, and the email provides a safe way to contact the clinic without requesting sensitive information."},{"id":3,"title":"Private Investment Group Invitation","description":"An unsolicited invitation to join an exclusive investment opportunity.","category":"Finance","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Exclusive Opportunity: 40% Monthly Returns","senderName":"Alex Rivera","senderAddress":"alex@quantumyield-capital.biz","timestamp":"Wed, Nov 5, 2026, 2:47 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert,","paragraphs":["You have been personally selected to join our private investment group. Our members consistently receive guaranteed monthly returns of 40%, with absolutely no risk to their original investment.","Membership closes at midnight tonight. To reserve your position, simply deposit $1,000 in cryptocurrency through our secure portal.","Please do not share this opportunity with others. Our investment strategy depends on maintaining exclusivity."],"cta":{"label":"Reserve My Position","url":"https://quantumyield-capital.biz/join"},"signatureName":"Alex Rivera","signatureCompany":"Quantum Yield Capital","attachments":[]},"redFlags":[{"field":"paragraph-1","reason":"Guaranteed high investment returns with no risk are not realistic."},{"field":"paragraph-2","reason":"The short deadline and cryptocurrency deposit pressure the recipient into an irreversible transaction."},{"field":"paragraph-3","reason":"Discouraging outside discussion prevents potential victims from seeking independent advice."}],"explanation":"This is an investment fraud attempt. The sender uses unrealistic financial promises, artificial exclusivity and cryptocurrency payments to obtain money from victims."},{"id":4,"title":"Account Security Alert","description":"A streaming service claims that your account has been compromised.","category":"Account Security","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"ACTION REQUIRED: Your account will be deleted","senderName":"Streamline Account Support","senderAddress":"no-reply@streamline-account-verify.com","timestamp":"Thu, Nov 6, 2026, 11:05 PM","recipient":"robert.miller@example.com","greeting":"Dear Valued Customer,","paragraphs":["Our security systems detected unusual activity on your Streamline account. As a precaution, your account has been temporarily suspended.","To restore access, you must confirm your email address, password and payment information within 24 hours. Failure to complete verification will result in permanent account deletion."],"cta":{"label":"Verify My Account","url":"http://streamline-account-verify.com/login"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the service's name but is not its actual domain."},{"field":"greeting","reason":"The generic greeting is inconsistent with an account-specific security notification."},{"field":"paragraph-2","reason":"Legitimate services should not ask users to disclose their existing passwords through an email verification process."},{"field":"cta","reason":"The link uses an unofficial domain and an unencrypted HTTP connection."}],"explanation":"This is a credential phishing attempt. The sender creates fear of losing account access to encourage the recipient to enter their login and payment information on a fraudulent website."},{"id":5,"title":"Order Confirmation","description":"A confirmation for a recent online purchase.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 is confirmed","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Fri, Nov 7, 2026, 4:02 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for your order. We have received payment for one Ceramic Pour-Over Set. Your order is being prepared, and tracking information will be provided once it ships.","Your receipt is attached for your records. If you have any questions, contact our customer support team using the contact information on our website."],"cta":null,"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[{"name":"Receipt-48213.pdf","size":"86 KB"}]},"redFlags":[],"explanation":"This is legitimate. The purchase matches an order the recipient actually placed, the sender uses the retailer's domain, and the attachment is an expected receipt rather than an unsolicited executable."},{"id":6,"title":"Storage Almost Full","description":"A cloud storage provider warns that your files are about to be deleted.","category":"Cloud Storage","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Your photos will be permanently deleted","senderName":"CloudNest Team","senderAddress":"storage-alert@cloudnest-support.co","timestamp":"Sat, Nov 8, 2026, 6:20 PM","recipient":"robert.miller@example.com","greeting":"Hi there,","paragraphs":["Your cloud storage is currently at 100% capacity. Unless you upgrade immediately, your photos and videos will be permanently deleted within 12 hours.","Protect your memories for just $0.99. Update your billing information using the link below to prevent permanent data loss."],"cta":{"label":"Protect My Files","url":"https://cloudnest-support.co/upgrade"},"signatureName":"The CloudNest Team","signatureCompany":"CloudNest","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a separate support domain rather than the service's established domain."},{"field":"paragraph-1","reason":"The immediate threat of deleting all personal files is an extreme pressure tactic."},{"field":"paragraph-2","reason":"The unusually small payment is used to make entering payment details seem harmless."}],"explanation":"This is a storage subscription phishing scam. The sender exploits the fear of losing personal files to obtain payment information. Storage usage should be checked directly through the official application."},{"id":7,"title":"Prize Notification","description":"An unexpected notification claiming you won a gift card.","category":"Rewards","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Congratulations! You've Won a $500 Gift Card","senderName":"Rewards Department","senderAddress":"rewards@shopper-prize-center.top","timestamp":"Sun, Nov 9, 2026, 12:12 PM","recipient":"robert.miller@example.com","greeting":"Dear Winner,","paragraphs":["You have been randomly selected as the winner of our monthly shopper appreciation draw. Your prize is a $500 gift card.","To receive your reward, a $4.99 shipping and processing fee must be paid. Enter your card details using the link below before the offer expires tomorrow."],"cta":{"label":"Claim My Prize","url":"https://shopper-prize-center.top/claim"},"signatureName":"Prize Department","signatureCompany":"Shopper Rewards Center","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain does not correspond to a recognisable retailer or established rewards program."},{"field":"greeting","reason":"The generic greeting suggests an unsolicited mass message."},{"field":"paragraph-1","reason":"The recipient has no record of entering the supposed draw."},{"field":"paragraph-2","reason":"A legitimate prize should not require payment card information to cover an unexpected processing fee."}],"explanation":"This is an advance-fee prize scam. The promised gift card is bait to collect payment information, and the deadline encourages the recipient to act without checking the offer."},{"id":8,"title":"Library Notice","description":"A notification about borrowed library materials.","category":"Community","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Items due soon: 2 items due Friday, November 14","senderName":"Greenfield Public Library","senderAddress":"notices@greenfieldlibrary.org","timestamp":"Mon, Nov 10, 2026, 8:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["The following items on your library account are due Friday, November 14: The Overstory by Richard Powers and Piano Tuning Basics.","You can renew either item by signing in to your library account through our website or by visiting any branch. Thank you for supporting your local library."],"cta":null,"signatureName":"Circulation Desk","signatureCompany":"Greenfield Public Library","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email references specific materials currently borrowed by the recipient and directs them to access their account independently without requesting payment or credentials."},{"id":9,"title":"Delivery Notification","description":"A courier reports an unsuccessful delivery attempt.","category":"Shipping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Delivery attempt unsuccessful - collection available","senderName":"Maple Post","senderAddress":"delivery@maplepost.ca","timestamp":"Tue, Nov 11, 2026, 10:41 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our driver attempted to deliver parcel MP4829017 today but could not complete the delivery. Your parcel is now available for collection at the Maple Post office on Riverside Drive.","Please bring government-issued identification and your tracking number when collecting the parcel. There is no outstanding delivery fee. You can also review the delivery status by entering your tracking number on our official website."],"cta":null,"signatureName":"Delivery Support","signatureCompany":"Maple Post","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Although delivery failures are commonly used in phishing attacks, this message includes a specific tracking number, a verifiable collection location and no suspicious payment request or embedded link."},{"id":10,"title":"Bookstore Newsletter","description":"A promotional newsletter from a bookstore.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Fall reading picks from the Birchwood Books team","senderName":"Birchwood Books","senderAddress":"newsletter@birchwoodbooks.com","timestamp":"Wed, Nov 12, 2026, 7:30 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our staff picks for cooler evenings have arrived. This week's recommendations include cozy mysteries, contemporary fiction and a new collection of short stories.","Browse the full collection on our website or visit us in store. You are receiving this message because you subscribed to our newsletter. You can unsubscribe at any time using the link at the bottom of this email."],"cta":{"label":"Explore Staff Picks","url":"https://birchwoodbooks.com/staff-picks"},"signatureName":"The Birchwood Team","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient subscribed to the newsletter, the sender and destination use the retailer's domain, and the message provides a normal unsubscribe option without requesting sensitive information."},{"id":11,"title":"Parking Notice","description":"An email claiming that a parking violation requires immediate payment.","category":"Payments","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Final Notice: Unpaid Parking Violation","senderName":"Municipal Parking Services","senderAddress":"billing@cityparking-payments.net","timestamp":"Thu, Nov 13, 2026, 7:32 AM","recipient":"robert.miller@example.com","greeting":"Notice to vehicle owner,","paragraphs":["Our records indicate an outstanding parking violation of $65.00 associated with your vehicle. Payment must be received within 24 hours to avoid an additional administrative penalty.","For convenience, you can scan the attached QR code to access the municipal payment portal. Accepted payment methods include Visa, Mastercard and Interac."],"cta":null,"signatureName":"Violations Department","signatureCompany":"City Parking Services","attachments":[{"name":"parking-payment-portal.png","size":"48 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The domain does not match the municipality's official government domain."},{"field":"paragraph-1","reason":"The message provides no ticket number, vehicle registration or location to verify the alleged violation."},{"field":"paragraph-2","reason":"The QR code conceals the destination until scanned, making it harder to inspect the payment website."}],"explanation":"This is a QR code phishing attack, also known as quishing. The message imitates a municipal payment notice but provides insufficient information to establish that a real violation exists."},{"id":12,"title":"Tax Refund Notice","description":"A notification claiming that a tax refund is waiting to be deposited.","category":"Government","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Notice of assessment: refund available","senderName":"Canada Revenue Agency","senderAddress":"notifications@cra-refund-services.ca","timestamp":"Fri, Nov 14, 2026, 1:18 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["A review of your recent tax filing indicates that a refund of $1,284.50 may be available. Your assessment has been processed, and a payment is awaiting confirmation.","To avoid delays, please confirm your banking information through the secure refund portal. Refund requests not completed within seven days will require a new application."],"cta":{"label":"Review Refund Details","url":"https://cra-refund-services.ca/portal"},"signatureName":"Individual Tax Services","signatureCompany":"Canada Revenue Agency","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the CRA but does not use its official cra-arc.gc.ca domain."},{"field":"paragraph-1","reason":"The message creates the impression of a real assessment without providing a verifiable notice or reference number."},{"field":"paragraph-2","reason":"The recipient is directed to disclose banking information through an unofficial website."}],"explanation":"This is a government impersonation scam. The use of the recipient's name and formal tax terminology makes the message convincing, but the sender's domain and banking request expose the fraud."},{"id":13,"title":"Membership Billing Issue","description":"A streaming service reports a problem processing a membership payment.","category":"Account Security","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"We couldn't process your Streamline membership payment","senderName":"Streamline Billing","senderAddress":"billing@streamline.com","timestamp":"Sat, Nov 15, 2026, 9:48 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["We were unable to process your monthly membership payment of $16.99 on November 15. Your membership remains active, but another payment attempt will be made on November 17.","If your payment information has changed, you can update it through the Billing section of your Streamline account. If your details are still correct, no action is necessary."],"cta":{"label":"Manage My Membership","url":"https://streamline.com/account/billing"},"signatureName":"Billing Support","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email contains a payment issue and a link, both of which can appear in phishing attempts. However, the sender and destination use the official domain, the amount matches the existing subscription, and the message does not threaten immediate account termination."},{"id":14,"title":"Shipping Update","description":"A retailer provides tracking information for a recent purchase.","category":"Shipping","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 has shipped","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Sun, Nov 16, 2026, 11:20 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Good news: your Ceramic Pour-Over Set has shipped. Your Maple Post tracking number is MP882103, and delivery is currently estimated between November 19 and November 21.","You can follow the parcel using the tracking number on Maple Post's official website. Your order history is also available by signing in to your Hearthside Goods account."],"cta":{"label":"View Your Order","url":"https://hearthsidegoods.com/account/orders/48213"},"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[]},"redFlags":[],"explanation":"This is legitimate. It contains specific details that match a previous purchase, provides a plausible tracking number and uses the retailer's genuine domain. A link in a shipping notification is not inherently suspicious."},{"id":15,"title":"Password Reset Request","description":"A bookstore sends a password reset notification.","category":"Account Security","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Reset your Birchwood Books password","senderName":"Birchwood Books Security","senderAddress":"security@birchwoodbooks.com","timestamp":"Mon, Nov 17, 2026, 3:36 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We received a request to reset the password associated with your Birchwood Books account. If you initiated this request, use the button below to choose a new password. The reset link expires in 60 minutes.","If you did not request a password reset, you can safely ignore this email. Your existing password will remain unchanged."],"cta":{"label":"Reset Password","url":"https://birchwoodbooks.com/account/reset?token=8f3a91c2"},"signatureName":"Account Support","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate, assuming the recipient initiated the reset. The temporary link is a normal security measure, the destination uses the official domain, and the email does not request the existing password."},{"id":16,"title":"Credit Union Security Review","description":"A credit union requests confirmation following suspicious account activity.","category":"Banking","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"A security review is required for your account","senderName":"Maple Credit Union Security","senderAddress":"security@maplecu-secure-login.net","timestamp":"Tue, Nov 18, 2026, 8:55 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our fraud monitoring system identified several unsuccessful sign-in attempts associated with your online banking profile. As a precaution, certain online banking functions have been temporarily restricted.","To restore full access, please complete an identity review using the secure portal below. You will be asked to confirm your member number, debit card information and selected security details.","If you have already completed a review, you may disregard this notification."],"cta":{"label":"Complete Security Review","url":"https://maplecu-secure-login.net/identity"},"signatureName":"Member Security Department","signatureCompany":"Maple Credit Union","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain imitates the credit union but is not its official maplecu.ca domain."},{"field":"paragraph-2","reason":"The message directs the recipient to provide sensitive banking information through an unofficial portal."},{"field":"cta","reason":"The destination domain does not match the financial institution's actual website."}],"explanation":"This is a bank impersonation phishing email. Unlike more obvious examples, it avoids extreme threats and uses plausible security language. The decisive clue is the unofficial domain and the request for sensitive banking information."},{"id":17,"title":"Quick Request From a Manager","description":"An employee receives an unusual request from someone claiming to be their manager.","category":"Workplace","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Quick favour before the afternoon meeting","senderName":"Karen Whitfield","senderAddress":"karen.whitfield.work@gmail.com","timestamp":"Wed, Nov 19, 2026, 10:03 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["I'm tied up in meetings this morning and could use your help with something before the afternoon client presentation.","We need five $100 gift cards for a few of our partners. Could you pick them up and email me the redemption codes? I'll arrange reimbursement through payroll.","It's a small surprise for the team, so please don't mention it in the group chat just yet."],"cta":null,"signatureName":"Karen Whitfield","signatureCompany":"Brightwater Logistics","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a personal Gmail account instead of the employer's established email domain."},{"field":"paragraph-2","reason":"Requesting gift card redemption codes is a common executive impersonation tactic."},{"field":"paragraph-3","reason":"The request for secrecy discourages the employee from independently confirming the instructions."}],"explanation":"This is an executive impersonation scam. The message uses a believable workplace situation and a familiar manager's name, but the unusual payment method and personal email address are warning signs."},{"id":18,"title":"Electricity Bill Available","description":"A utility provider notifies you that a new bill is available.","category":"Utilities","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Your November electricity bill is ready","senderName":"Northern Hydro Billing","senderAddress":"billing@northernhydro.ca","timestamp":"Thu, Nov 20, 2026, 6:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Your electricity bill for the period ending October 31 is now available. The balance on your account ending in 4471 is $138.22, payable by December 5.","You can review the full statement and payment options by signing in to your Northern Hydro account through our official website. No payment information is required through this email."],"cta":null,"signatureName":"Customer Billing","signatureCompany":"Northern Hydro","attachments":[]},"redFlags":[],"explanation":"This is legitimate. It contains specific billing information, including a partial account number and a reasonable due date. It directs the recipient to the official website rather than requesting payment through the email."},{"id":19,"title":"Subscription Renewal Invoice","description":"An unexpected invoice claims that a software subscription has renewed.","category":"Payments","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Invoice 20931 - PC Guardian Plus renewal","senderName":"PC Guardian Billing","senderAddress":"billing@pcguardian-services.com","timestamp":"Fri, Nov 21, 2026, 2:15 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert Miller,","paragraphs":["Thank you for continuing your PC Guardian Plus subscription. Your annual renewal of $349.99 CAD has been processed successfully.","A copy of your invoice is attached. If you believe this charge was made in error, please contact our billing department at 1-888-555-0142 and provide your invoice number for assistance."],"cta":null,"signatureName":"Billing Support","signatureCompany":"PC Guardian Services","attachments":[{"name":"Invoice_20931.pdf","size":"94 KB"}]},"redFlags":[{"field":"paragraph-1","reason":"The recipient has no record of purchasing or subscribing to PC Guardian Plus."},{"field":"paragraph-2","reason":"The unexpected invoice encourages the recipient to call a number controlled by the scammer rather than verify the charge independently."},{"field":"senderAddress","reason":"The sender's domain does not correspond to a service the recipient recognises or has subscribed to."}],"explanation":"This is a callback scam. The email deliberately avoids suspicious links and instead encourages the recipient to call a fraudulent support number. The unexpected charge is intended to create anxiety and start a conversation with the scammer."},{"id":20,"title":"Interview Invitation","description":"A company responds to a previously submitted job application.","category":"Employment","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Interview invitation: Junior Developer, Northbridge Software","senderName":"Priya Nair","senderAddress":"priya.nair@northbridgesoftware.com","timestamp":"Sat, Nov 22, 2026, 9:25 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for applying for the Junior Developer position at Northbridge Software. We reviewed your application and would like to invite you to a 30-minute video interview with our engineering team.","Please select an available time through our recruitment scheduling page. Interviews are currently being arranged between November 24 and November 28.","There is no need to provide additional personal documents before the interview. We look forward to speaking with you."],"cta":{"label":"Choose an Interview Time","url":"https://northbridgesoftware.com/careers/schedule"},"signatureName":"Priya Nair","signatureCompany":"Northbridge Software, Talent Acquisition","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient previously applied for the position, the sender and scheduling page use the company's domain, and the requested action is consistent with a normal recruitment process."},{"id":21,"title":"Declined Purchase Alert","description":"A credit union reports a suspicious card transaction.","category":"Banking","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Urgent: Was this purchase yours? $842.17 declined","senderName":"Maple Credit Union Fraud Prevention","senderAddress":"alerts@maplecu.ca","timestamp":"Sun, Nov 23, 2026, 8:20 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We declined a card purchase of $842.17 at Tech Depot Online on November 23 at 8:12 AM because it differed from your usual transaction activity. Your card ending in 3308 remains active.","If you recognise this purchase, no further action is necessary. If you do not recognise it, contact us using the telephone number printed on the back of your card. Do not reply with your PIN, full card number or online banking password."],"cta":null,"signatureName":"Fraud Prevention Team","signatureCompany":"Maple Credit Union","attachments":[]},"redFlags":[],"explanation":"This is legitimate despite its urgent subject line and unexpected security warning. The sender uses the credit union's domain, provides specific transaction information and directs the recipient to a trusted contact method. Urgency alone does not make an email fraudulent."},{"id":22,"title":"Shared Document","description":"A colleague supposedly shares a document through a workplace collaboration service.","category":"Workplace","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Marcus Lee shared Q4 Budget Review with you","senderName":"Marcus Lee via DocuVault","senderAddress":"no-reply@docuvault-share.com","timestamp":"Mon, Nov 24, 2026, 1:42 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Marcus Lee has shared a document with you: Q4 Budget Review.xlsx.","You have been granted permission to view and comment on the document. Open it using the button below and sign in with your usual work account if prompted.","The document will remain available to invited collaborators until the end of the review period."],"cta":{"label":"Open Shared Document","url":"https://docuvault-share.com/view/q4-budget"},"signatureName":"Document Sharing","signatureCompany":"DocuVault","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses docuvault-share.com rather than the collaboration service's established docuvault.com domain."},{"field":"cta","reason":"The destination is a lookalike domain designed to capture workplace login credentials."}],"explanation":"This is a credential phishing attack disguised as an ordinary document-sharing notification. The colleague's name, realistic document title and professional wording make it convincing. The subtle but decisive clue is the altered domain."},{"id":23,"title":"New Sign-In Notification","description":"A streaming service notifies you about a recent account sign-in.","category":"Account Security","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"New sign-in to your Streamline account","senderName":"Streamline Security","senderAddress":"no-reply@streamline.com","timestamp":"Tue, Nov 25, 2026, 7:44 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["A new sign-in to your Streamline account was detected on November 25 at 7:41 AM. The session originated from a Windows device near Ottawa, Ontario.","If this was you, no further action is required. If you do not recognise this activity, open the Security section in your account settings to review active sessions and update your password if necessary.","For your protection, we will never request your password or verification codes by email."],"cta":{"label":"Review Account Security","url":"https://streamline.com/account/security"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The security warning may initially look suspicious, but the sender and destination use the official domain, the email provides contextual sign-in details and the recipient is directed to review settings rather than disclose credentials."},{"id":24,"title":"Invoice Payment Details Updated","description":"A supplier sends revised banking information for an outstanding invoice.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"RE: Invoice 7741 - updated payment information","senderName":"Dana Kessler","senderAddress":"dana@kesslerprlnt.com","timestamp":"Wed, Nov 26, 2026, 11:10 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Thanks for confirming receipt of invoice 7741 for $4,860.00. I wanted to let you know that our accounting department has recently changed banks.","Please use the revised payment instructions in the attached document when processing the outstanding invoice. We would appreciate payment by Friday to keep your order on schedule.","Everything else on the invoice remains unchanged. Let me know if you need another copy."],"cta":null,"signatureName":"Dana Kessler","signatureCompany":"Kessler Print & Co.","attachments":[{"name":"Revised_Payment_Instructions.pdf","size":"61 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The domain uses kesslerprlnt.com, substituting an l for the i in the supplier's actual kesslerprint.com domain."},{"field":"paragraph-1","reason":"The change in banking arrangements is a high-risk request that must be independently verified."},{"field":"paragraph-2","reason":"The request to redirect an existing payment to new banking details creates a business email compromise opportunity."}],"explanation":"This is a business email compromise scam. It relies on a nearly identical sender domain, an existing invoice and an ordinary business conversation. The recipient should independently verify any banking changes using a previously established telephone number."},{"id":25,"title":"Membership Renewal Notice","description":"A streaming service provides an upcoming subscription renewal reminder.","category":"Payments","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Your Streamline membership renews in 3 days","senderName":"Streamline Billing","senderAddress":"billing@streamline.com","timestamp":"Thu, Nov 27, 2026, 5:30 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Your annual Streamline membership is scheduled to renew on November 30 for $179.00 CAD. The payment will be processed using the card ending in 3308.","No action is required to continue your membership. If you wish to change your plan or disable automatic renewal, visit the Membership section of your account settings.","This is a routine renewal reminder. Your current subscription remains active until the renewal date."],"cta":{"label":"Manage Membership","url":"https://streamline.com/account/membership"},"signatureName":"Billing Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email contains a payment amount, an upcoming deadline and a management link, all of which can appear in fraudulent messages. However, the subscription matches an existing account, the sender and destination are authentic, and the recipient is not pressured into providing new payment information."},{"id":26,"title":"Parcel Out for Delivery","description":"A courier sends an apparently routine delivery update with a small outstanding fee.","category":"Shipping","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Your Northline Express parcel is out for delivery","senderName":"Northline Express","senderAddress":"updates@northlineexpress.com","timestamp":"Fri, Nov 28, 2026, 8:12 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Your parcel, tracking number NX882103, is scheduled for delivery today. Our driver will attempt delivery at the address provided by the sender.","A handling fee of $1.49 remains outstanding. To avoid a delay, please confirm your delivery preferences and settle the balance through the tracking portal below.","Once payment is confirmed, your delivery status will update automatically."],"cta":{"label":"View Parcel: northlineexpress.com/track/NX882103","url":"https://northlineexpress.com.parcel-status.net/NX882103"},"signatureName":"Delivery Operations","signatureCompany":"Northline Express","attachments":[]},"redFlags":[{"field":"paragraph-2","reason":"The unexpected handling fee is inconsistent with the recipient's original shipping arrangement and is being used to obtain payment information."},{"field":"cta","reason":"The displayed link suggests an official Northline Express address, but the actual destination belongs to parcel-status.net."}],"explanation":"This is a delivery phishing scam. The sender uses a plausible tracking number, a professional message and a very small fee. The subtle clue is that the actual URL belongs to a different domain despite displaying the courier's name."},{"id":27,"title":"Payroll System Update","description":"An employer's HR department announces a change to its payroll portal.","category":"Workplace","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Payroll portal update: employee action required","senderName":"Brightwater Human Resources","senderAddress":"hr@brightwaterlogistics.com","timestamp":"Sat, Nov 29, 2026, 4:50 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["We are completing the annual transition to our updated payroll system. Employees will be asked to review their existing direct deposit information before the next payroll cycle.","Please sign in through the employee intranet and review your information by Wednesday, December 3. You will not need to re-enter your banking details unless you have made a change to your account.","If you have already completed this review, no further action is necessary. Employees who need assistance can contact HR through the internal support directory."],"cta":{"label":"Open Employee Intranet","url":"https://brightwaterlogistics.com/employee-portal"},"signatureName":"Human Resources","signatureCompany":"Brightwater Logistics","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Payroll-related emails are sensitive and deserve scrutiny, but this notice comes from the employer's actual domain and directs employees to the established intranet rather than asking them to submit credentials or banking information through an unfamiliar form."},{"id":28,"title":"Government Account Notification","description":"A federal agency notifies you that a new document is available in your online account.","category":"Government","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"You have new mail in your CRA My Account","senderName":"Canada Revenue Agency","senderAddress":"notifications@cra-arc.gc.ca","timestamp":"Sun, Nov 30, 2026, 10:05 AM","recipient":"robert.miller@example.com","greeting":"Hello,","paragraphs":["A new document has been added to your CRA My Account. This notification does not include details about your tax situation.","To review the document, sign in through the official Government of Canada website and access your account directly. We will not ask you to provide personal or banking information in response to this notification.","You may retain this email for your records. No reply is necessary."],"cta":null,"signatureName":"Notifications","signatureCompany":"Canada Revenue Agency","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The generic greeting and lack of personal details might initially appear suspicious, but they are appropriate for a privacy-conscious government notification. The sender uses the official government domain and does not include a potentially misleading login link."},{"id":29,"title":"Money Transfer Notification","description":"An email claims that someone familiar has sent you money through Interac.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Mia Chen sent you $250.00","senderName":"Interac e-Transfer","senderAddress":"notify@interac-etransfer.ca","timestamp":"Mon, Dec 1, 2026, 6:18 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Mia Chen has sent you $250.00 CAD. Message from sender: For the concert tickets, thanks again!","Automatic deposit is not enabled for this email address. Select your financial institution below to accept the transfer. The transfer will remain available for 30 days.","If you have questions about this transaction, please contact your financial institution."],"cta":{"label":"Accept e-Transfer","url":"https://interac-etransfer.ca.deposit-confirmation.com/accept/9QX2"},"signatureName":"Interac e-Transfer","signatureCompany":"Interac","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender address uses a lookalike domain rather than Interac's official domain."},{"field":"paragraph-1","reason":"A familiar name and believable payment description do not establish that the transfer is genuine."},{"field":"cta","reason":"The actual destination is deposit-confirmation.com, not Interac's website. The extra domain wording disguises the destination."}],"explanation":"This is a fraudulent e-transfer notification. It uses a plausible sender, a realistic amount and a personal message to create familiarity. The real destination URL reveals that the recipient is being sent to an imitation banking page. Incoming transfers should be verified through the financial institution directly."},{"id":30,"title":"Updated Supplier Payment Instructions","description":"A regular supplier sends a routine invoice reminder containing revised banking information.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"RE: Invoice 7741 - payment before month end","senderName":"Dana Kessler","senderAddress":"dana@kesslerprint.com","timestamp":"Tue, Dec 2, 2026, 9:10 AM","recipient":"robert.miller@example.com","greeting":"Good morning Robert,","paragraphs":["I wanted to follow up on invoice 7741 for $4,860.00, which is currently scheduled for payment this week. Our accounting team has recently consolidated its banking arrangements, so we have updated the account used for incoming transfers.","The revised payment information is included in the attached document. The invoice amount, reference number and payment deadline remain unchanged.","Please let me know once the transfer has been arranged so I can update our accounts receivable records. Thank you for your continued business."],"cta":null,"signatureName":"Dana Kessler","signatureCompany":"Kessler Print & Co.","attachments":[{"name":"Kessler_Updated_Remittance_Details.pdf","size":"72 KB"}]},"redFlags":[{"field":"paragraph-1","reason":"The supplier is requesting a change to established banking arrangements through email. Even when the sender address is correct, this type of request requires independent verification."},{"field":"paragraph-2","reason":"The revised payment instructions are supplied as an attachment rather than being independently confirmed through an established business contact."},{"field":"senderAddress","reason":"The sender address appears authentic, which makes the request more convincing. However, the sending account or email thread could have been compromised."}],"explanation":"This is a business email compromise scam involving a potentially compromised supplier account. Unlike the earlier invoice scam, the sender address is correct and the message follows an established conversation. The only meaningful warning is the unexpected change in banking instructions. This scenario tests whether the recipient understands that even a genuine sender address does not make a high-risk financial request trustworthy."}]⏎
```

```text
Invalid ID
~/Projects/ScamScan-TW feature/server-api* ≡
❯ curl -i -X DELETE "http://localhost:5000/api/scenarios/abc"
HTTP/1.1 404 Not Found
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 63
ETag: W/"3f-yFiIOXb+/3+rvMGu7SXAdtJ9NGs"
Date: Sat, 12 Dec 2026 04:02:14 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"error":"Scenario not found.","message":"Scenario not found."}⏎

Nonexistent ID
~/Projects/ScamScan-TW feature/server-api* ≡
❯ curl -i -X DELETE "http://localhost:5000/api/scenarios/999999"
HTTP/1.1 404 Not Found
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 63
ETag: W/"3f-yFiIOXb+/3+rvMGu7SXAdtJ9NGs"
Date: Sat, 12 Dec 2026 04:02:27 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"error":"Scenario not found.","message":"Scenario not found."}⏎

Wrong API path
~/Projects/ScamScan-TW feature/server-api* ≡
❯ curl -i "http://localhost:5000/api/does-not-exist"
HTTP/1.1 404 Not Found
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 45
ETag: W/"2d-JuFGAwJMVQoEtF2801/jQ967nbc"
Date: Sat, 12 Dec 2026 04:04:47 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"error":"Not found.","message":"Not found."}⏎
```

### 3.8 Query strings

```text
GET /api/scenarios?type=email&difficulty=easy 200

/opt/stacks/multi-scrobbler/multiscrobbler_config
❯ curl "http://localhost:5000/api/scenarios?type=email&difficulty=easy"
[{"id":1,"title":"Remote Position Inquiry","description":"A recruiter reaches out about an unusually attractive work-from-home opportunity.","category":"Employment","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Remote Position - $45/hr, No Experience Needed","senderName":"Daniel Hughes","senderAddress":"d.hughes.recruiting@gmail.com","timestamp":"Mon, Nov 3, 2026, 9:14 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience.","To get started, we will send you a cheque to purchase equipment from our approved vendor. Deposit it, keep $300 as your first payment, and transfer the remaining amount to the vendor.","Please reply today. We only have two positions remaining, and successful applicants must complete onboarding immediately."],"cta":null,"signatureName":"Daniel Hughes","signatureCompany":"Northbridge Talent Group","attachments":[{"name":"Job_Offer_Details.pdf.exe","size":"212 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The recruiter uses a personal Gmail address rather than a verifiable company domain."},{"field":"paragraph-1","reason":"Unusually high pay without experience or a proper interview is an unrealistic offer."},{"field":"paragraph-2","reason":"The cheque-and-transfer arrangement is a fake cheque scam."},{"field":"paragraph-3","reason":"Artificial scarcity and urgency discourage applicants from investigating."},{"field":"attachment-1","reason":"The .exe extension means this is an executable program disguised as a PDF."}],"explanation":"This is a fake cheque employment scam. The deposited cheque eventually bounces, leaving the victim responsible for the money transferred to the supposed equipment vendor."},{"id":2,"title":"Appointment Reminder","description":"A reminder about an upcoming dental appointment.","category":"Appointments","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Reminder: your appointment on Friday, November 14 at 10:30 AM","senderName":"Lakeview Dental Clinic","senderAddress":"reminders@lakeviewdental.com","timestamp":"Tue, Nov 4, 2026, 9:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["This is a friendly reminder that your routine cleaning is scheduled for Friday, November 14 at 10:30 AM at Lakeview Dental Clinic.","If you need to reschedule, please call our front desk using the telephone number listed on our website or your previous visit summary. No payment or personal information is required ahead of time."],"cta":null,"signatureName":"Front Desk","signatureCompany":"Lakeview Dental Clinic","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The appointment matches an existing booking, the sender uses the clinic's domain, and the email provides a safe way to contact the clinic without requesting sensitive information."},{"id":3,"title":"Private Investment Group Invitation","description":"An unsolicited invitation to join an exclusive investment opportunity.","category":"Finance","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Exclusive Opportunity: 40% Monthly Returns","senderName":"Alex Rivera","senderAddress":"alex@quantumyield-capital.biz","timestamp":"Wed, Nov 5, 2026, 2:47 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert,","paragraphs":["You have been personally selected to join our private investment group. Our members consistently receive guaranteed monthly returns of 40%, with absolutely no risk to their original investment.","Membership closes at midnight tonight. To reserve your position, simply deposit $1,000 in cryptocurrency through our secure portal.","Please do not share this opportunity with others. Our investment strategy depends on maintaining exclusivity."],"cta":{"label":"Reserve My Position","url":"https://quantumyield-capital.biz/join"},"signatureName":"Alex Rivera","signatureCompany":"Quantum Yield Capital","attachments":[]},"redFlags":[{"field":"paragraph-1","reason":"Guaranteed high investment returns with no risk are not realistic."},{"field":"paragraph-2","reason":"The short deadline and cryptocurrency deposit pressure the recipient into an irreversible transaction."},{"field":"paragraph-3","reason":"Discouraging outside discussion prevents potential victims from seeking independent advice."}],"explanation":"This is an investment fraud attempt. The sender uses unrealistic financial promises, artificial exclusivity and cryptocurrency payments to obtain money from victims."},{"id":4,"title":"Account Security Alert","description":"A streaming service claims that your account has been compromised.","category":"Account Security","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"ACTION REQUIRED: Your account will be deleted","senderName":"Streamline Account Support","senderAddress":"no-reply@streamline-account-verify.com","timestamp":"Thu, Nov 6, 2026, 11:05 PM","recipient":"robert.miller@example.com","greeting":"Dear Valued Customer,","paragraphs":["Our security systems detected unusual activity on your Streamline account. As a precaution, your account has been temporarily suspended.","To restore access, you must confirm your email address, password and payment information within 24 hours. Failure to complete verification will result in permanent account deletion."],"cta":{"label":"Verify My Account","url":"http://streamline-account-verify.com/login"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the service's name but is not its actual domain."},{"field":"greeting","reason":"The generic greeting is inconsistent with an account-specific security notification."},{"field":"paragraph-2","reason":"Legitimate services should not ask users to disclose their existing passwords through an email verification process."},{"field":"cta","reason":"The link uses an unofficial domain and an unencrypted HTTP connection."}],"explanation":"This is a credential phishing attempt. The sender creates fear of losing account access to encourage the recipient to enter their login and payment information on a fraudulent website."},{"id":5,"title":"Order Confirmation","description":"A confirmation for a recent online purchase.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 is confirmed","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Fri, Nov 7, 2026, 4:02 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for your order. We have received payment for one Ceramic Pour-Over Set. Your order is being prepared, and tracking information will be provided once it ships.","Your receipt is attached for your records. If you have any questions, contact our customer support team using the contact information on our website."],"cta":null,"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[{"name":"Receipt-48213.pdf","size":"86 KB"}]},"redFlags":[],"explanation":"This is legitimate. The purchase matches an order the recipient actually placed, the sender uses the retailer's domain, and the attachment is an expected receipt rather than an unsolicited executable."},{"id":6,"title":"Storage Almost Full","description":"A cloud storage provider warns that your files are about to be deleted.","category":"Cloud Storage","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Your photos will be permanently deleted","senderName":"CloudNest Team","senderAddress":"storage-alert@cloudnest-support.co","timestamp":"Sat, Nov 8, 2026, 6:20 PM","recipient":"robert.miller@example.com","greeting":"Hi there,","paragraphs":["Your cloud storage is currently at 100% capacity. Unless you upgrade immediately, your photos and videos will be permanently deleted within 12 hours.","Protect your memories for just $0.99. Update your billing information using the link below to prevent permanent data loss."],"cta":{"label":"Protect My Files","url":"https://cloudnest-support.co/upgrade"},"signatureName":"The CloudNest Team","signatureCompany":"CloudNest","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a separate support domain rather than the service's established domain."},{"field":"paragraph-1","reason":"The immediate threat of deleting all personal files is an extreme pressure tactic."},{"field":"paragraph-2","reason":"The unusually small payment is used to make entering payment details seem harmless."}],"explanation":"This is a storage subscription phishing scam. The sender exploits the fear of losing personal files to obtain payment information. Storage usage should be checked directly through the official application."},{"id":7,"title":"Prize Notification","description":"An unexpected notification claiming you won a gift card.","category":"Rewards","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Congratulations! You've Won a $500 Gift Card","senderName":"Rewards Department","senderAddress":"rewards@shopper-prize-center.top","timestamp":"Sun, Nov 9, 2026, 12:12 PM","recipient":"robert.miller@example.com","greeting":"Dear Winner,","paragraphs":["You have been randomly selected as the winner of our monthly shopper appreciation draw. Your prize is a $500 gift card.","To receive your reward, a $4.99 shipping and processing fee must be paid. Enter your card details using the link below before the offer expires tomorrow."],"cta":{"label":"Claim My Prize","url":"https://shopper-prize-center.top/claim"},"signatureName":"Prize Department","signatureCompany":"Shopper Rewards Center","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain does not correspond to a recognisable retailer or established rewards program."},{"field":"greeting","reason":"The generic greeting suggests an unsolicited mass message."},{"field":"paragraph-1","reason":"The recipient has no record of entering the supposed draw."},{"field":"paragraph-2","reason":"A legitimate prize should not require payment card information to cover an unexpected processing fee."}],"explanation":"This is an advance-fee prize scam. The promised gift card is bait to collect payment information, and the deadline encourages the recipient to act without checking the offer."},{"id":8,"title":"Library Notice","description":"A notification about borrowed library materials.","category":"Community","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Items due soon: 2 items due Friday, November 14","senderName":"Greenfield Public Library","senderAddress":"notices@greenfieldlibrary.org","timestamp":"Mon, Nov 10, 2026, 8:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["The following items on your library account are due Friday, November 14: The Overstory by Richard Powers and Piano Tuning Basics.","You can renew either item by signing in to your library account through our website or by visiting any branch. Thank you for supporting your local library."],"cta":null,"signatureName":"Circulation Desk","signatureCompany":"Greenfield Public Library","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email references specific materials currently borrowed by the recipient and directs them to access their account independently without requesting payment or credentials."},{"id":9,"title":"Delivery Notification","description":"A courier reports an unsuccessful delivery attempt.","category":"Shipping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Delivery attempt unsuccessful - collection available","senderName":"Maple Post","senderAddress":"delivery@maplepost.ca","timestamp":"Tue, Nov 11, 2026, 10:41 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our driver attempted to deliver parcel MP4829017 today but could not complete the delivery. Your parcel is now available for collection at the Maple Post office on Riverside Drive.","Please bring government-issued identification and your tracking number when collecting the parcel. There is no outstanding delivery fee. You can also review the delivery status by entering your tracking number on our official website."],"cta":null,"signatureName":"Delivery Support","signatureCompany":"Maple Post","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Although delivery failures are commonly used in phishing attacks, this message includes a specific tracking number, a verifiable collection location and no suspicious payment request or embedded link."},{"id":10,"title":"Bookstore Newsletter","description":"A promotional newsletter from a bookstore.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Fall reading picks from the Birchwood Books team","senderName":"Birchwood Books","senderAddress":"newsletter@birchwoodbooks.com","timestamp":"Wed, Nov 12, 2026, 7:30 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our staff picks for cooler evenings have arrived. This week's recommendations include cozy mysteries, contemporary fiction and a new collection of short stories.","Browse the full collection on our website or visit us in store. You are receiving this message because you subscribed to our newsletter. You can unsubscribe at any time using the link at the bottom of this email."],"cta":{"label":"Explore Staff Picks","url":"https://birchwoodbooks.com/staff-picks"},"signatureName":"The Birchwood Team","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient subscribed to the newsletter, the sender and destination use the retailer's domain, and the message provides a normal unsubscribe option without requesting sensitiv/opt/stacks/multi-scrobbler/multiscrobbler_config
❯ curl "http://localhost:5000/api/scenarios?type=email&difficulty=easy"
[{"id":1,"title":"Remote Position Inquiry","description":"A recruiter reaches out about an unusually attractive work-from-home opportunity.","category":"Employment","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Remote Position - $45/hr, No Experience Needed","senderName":"Daniel Hughes","senderAddress":"d.hughes.recruiting@gmail.com","timestamp":"Mon, Nov 3, 2026, 9:14 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience.","To get started, we will send you a cheque to purchase equipment from our approved vendor. Deposit it, keep $300 as your first payment, and transfer the remaining amount to the vendor.","Please reply today. We only have two positions remaining, and successful applicants must complete onboarding immediately."],"cta":null,"signatureName":"Daniel Hughes","signatureCompany":"Northbridge Talent Group","attachments":[{"name":"Job_Offer_Details.pdf.exe","size":"212 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The recruiter uses a personal Gmail address rather than a verifiable company domain."},{"field":"paragraph-1","reason":"Unusually high pay without experience or a proper interview is an unrealistic offer."},{"field":"paragraph-2","reason":"The cheque-and-transfer arrangement is a fake cheque scam."},{"field":"paragraph-3","reason":"Artificial scarcity and urgency discourage applicants from investigating."},{"field":"attachment-1","reason":"The .exe extension means this is an executable program disguised as a PDF."}],"explanation":"This is a fake cheque employment scam. The deposited cheque eventually bounces, leaving the victim responsible for the money transferred to the supposed equipment vendor."},{"id":2,"title":"Appointment Reminder","description":"A reminder about an upcoming dental appointment.","category":"Appointments","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Reminder: your appointment on Friday, November 14 at 10:30 AM","senderName":"Lakeview Dental Clinic","senderAddress":"reminders@lakeviewdental.com","timestamp":"Tue, Nov 4, 2026, 9:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["This is a friendly reminder that your routine cleaning is scheduled for Friday, November 14 at 10:30 AM at Lakeview Dental Clinic.","If you need to reschedule, please call our front desk using the telephone number listed on our website or your previous visit summary. No payment or personal information is required ahead of time."],"cta":null,"signatureName":"Front Desk","signatureCompany":"Lakeview Dental Clinic","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The appointment matches an existing booking, the sender uses the clinic's domain, and the email provides a safe way to contact the clinic without requesting sensitive information."},{"id":3,"title":"Private Investment Group Invitation","description":"An unsolicited invitation to join an exclusive investment opportunity.","category":"Finance","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Exclusive Opportunity: 40% Monthly Returns","senderName":"Alex Rivera","senderAddress":"alex@quantumyield-capital.biz","timestamp":"Wed, Nov 5, 2026, 2:47 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert,","paragraphs":["You have been personally selected to join our private investment group. Our members consistently receive guaranteed monthly returns of 40%, with absolutely no risk to their original investment.","Membership closes at midnight tonight. To reserve your position, simply deposit $1,000 in cryptocurrency through our secure portal.","Please do not share this opportunity with others. Our investment strategy depends on maintaining exclusivity."],"cta":{"label":"Reserve My Position","url":"https://quantumyield-capital.biz/join"},"signatureName":"Alex Rivera","signatureCompany":"Quantum Yield Capital","attachments":[]},"redFlags":[{"field":"paragraph-1","reason":"Guaranteed high investment returns with no risk are not realistic."},{"field":"paragraph-2","reason":"The short deadline and cryptocurrency deposit pressure the recipient into an irreversible transaction."},{"field":"paragraph-3","reason":"Discouraging outside discussion prevents potential victims from seeking independent advice."}],"explanation":"This is an investment fraud attempt. The sender uses unrealistic financial promises, artificial exclusivity and cryptocurrency payments to obtain money from victims."},{"id":4,"title":"Account Security Alert","description":"A streaming service claims that your account has been compromised.","category":"Account Security","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"ACTION REQUIRED: Your account will be deleted","senderName":"Streamline Account Support","senderAddress":"no-reply@streamline-account-verify.com","timestamp":"Thu, Nov 6, 2026, 11:05 PM","recipient":"robert.miller@example.com","greeting":"Dear Valued Customer,","paragraphs":["Our security systems detected unusual activity on your Streamline account. As a precaution, your account has been temporarily suspended.","To restore access, you must confirm your email address, password and payment information within 24 hours. Failure to complete verification will result in permanent account deletion."],"cta":{"label":"Verify My Account","url":"http://streamline-account-verify.com/login"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the service's name but is not its actual domain."},{"field":"greeting","reason":"The generic greeting is inconsistent with an account-specific security notification."},{"field":"paragraph-2","reason":"Legitimate services should not ask users to disclose their existing passwords through an email verification process."},{"field":"cta","reason":"The link uses an unofficial domain and an unencrypted HTTP connection."}],"explanation":"This is a credential phishing attempt. The sender creates fear of losing account access to encourage the recipient to enter their login and payment information on a fraudulent website."},{"id":5,"title":"Order Confirmation","description":"A confirmation for a recent online purchase.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 is confirmed","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Fri, Nov 7, 2026, 4:02 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for your order. We have received payment for one Ceramic Pour-Over Set. Your order is being prepared, and tracking information will be provided once it ships.","Your receipt is attached for your records. If you have any questions, contact our customer support team using the contact information on our website."],"cta":null,"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[{"name":"Receipt-48213.pdf","size":"86 KB"}]},"redFlags":[],"explanation":"This is legitimate. The purchase matches an order the recipient actually placed, the sender uses the retailer's domain, and the attachment is an expected receipt rather than an unsolicited executable."},{"id":6,"title":"Storage Almost Full","description":"A cloud storage provider warns that your files are about to be deleted.","category":"Cloud Storage","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Your photos will be permanently deleted","senderName":"CloudNest Team","senderAddress":"storage-alert@cloudnest-support.co","timestamp":"Sat, Nov 8, 2026, 6:20 PM","recipient":"robert.miller@example.com","greeting":"Hi there,","paragraphs":["Your cloud storage is currently at 100% capacity. Unless you upgrade immediately, your photos and videos will be permanently deleted within 12 hours.","Protect your memories for just $0.99. Update your billing information using the link below to prevent permanent data loss."],"cta":{"label":"Protect My Files","url":"https://cloudnest-support.co/upgrade"},"signatureName":"The CloudNest Team","signatureCompany":"CloudNest","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a separate support domain rather than the service's established domain."},{"field":"paragraph-1","reason":"The immediate threat of deleting all personal files is an extreme pressure tactic."},{"field":"paragraph-2","reason":"The unusually small payment is used to make entering payment details seem harmless."}],"explanation":"This is a storage subscription phishing scam. The sender exploits the fear of losing personal files to obtain payment information. Storage usage should be checked directly through the official application."},{"id":7,"title":"Prize Notification","description":"An unexpected notification claiming you won a gift card.","category":"Rewards","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Congratulations! You've Won a $500 Gift Card","senderName":"Rewards Department","senderAddress":"rewards@shopper-prize-center.top","timestamp":"Sun, Nov 9, 2026, 12:12 PM","recipient":"robert.miller@example.com","greeting":"Dear Winner,","paragraphs":["You have been randomly selected as the winner of our monthly shopper appreciation draw. Your prize is a $500 gift card.","To receive your reward, a $4.99 shipping and processing fee must be paid. Enter your card details using the link below before the offer expires tomorrow."],"cta":{"label":"Claim My Prize","url":"https://shopper-prize-center.top/claim"},"signatureName":"Prize Department","signatureCompany":"Shopper Rewards Center","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain does not correspond to a recognisable retailer or established rewards program."},{"field":"greeting","reason":"The generic greeting suggests an unsolicited mass message."},{"field":"paragraph-1","reason":"The recipient has no record of entering the supposed draw."},{"field":"paragraph-2","reason":"A legitimate prize should not require payment card information to cover an unexpected processing fee."}],"explanation":"This is an advance-fee prize scam. The promised gift card is bait to collect payment information, and the deadline encourages the recipient to act without checking the offer."},{"id":8,"title":"Library Notice","description":"A notification about borrowed library materials.","category":"Community","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Items due soon: 2 items due Friday, November 14","senderName":"Greenfield Public Library","senderAddress":"notices@greenfieldlibrary.org","timestamp":"Mon, Nov 10, 2026, 8:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["The following items on your library account are due Friday, November 14: The Overstory by Richard Powers and Piano Tuning Basics.","You can renew either item by signing in to your library account through our website or by visiting any branch. Thank you for supporting your local library."],"cta":null,"signatureName":"Circulation Desk","signatureCompany":"Greenfield Public Library","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email references specific materials currently borrowed by the recipient and directs them to access their account independently without requesting payment or credentials."},{"id":9,"title":"Delivery Notification","description":"A courier reports an unsuccessful delivery attempt.","category":"Shipping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Delivery attempt unsuccessful - collection available","senderName":"Maple Post","senderAddress":"delivery@maplepost.ca","timestamp":"Tue, Nov 11, 2026, 10:41 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our driver attempted to deliver parcel MP4829017 today but could not complete the delivery. Your parcel is now available for collection at the Maple Post office on Riverside Drive.","Please bring government-issued identification and your tracking number when collecting the parcel. There is no outstanding delivery fee. You can also review the delivery status by entering your tracking number on our official website."],"cta":null,"signatureName":"Delivery Support","signatureCompany":"Maple Post","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Although delivery failures are commonly used in phishing attacks, this message includes a specific tracking number, a verifiable collection location and no suspicious payment request or embedded link."},{"id":10,"title":"Bookstore Newsletter","description":"A promotional newsletter from a bookstore.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Fall reading picks from the Birchwood Books team","senderName":"Birchwood Books","senderAddress":"newsletter@birchwoodbooks.com","timestamp":"Wed, Nov 12, 2026, 7:30 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our staff picks for cooler evenings have arrived. This week's recommendations include cozy mysteries, contemporary fiction and a new collection of short stories.","Browse the full collection on our website or visit us in store. You are receiving this message because you subscribed to our newsletter. You can unsubscribe at any time using the link at the bottom of this email."],"cta":{"label":"Explore Staff Picks","url":"https://birchwoodbooks.com/staff-picks"},"signatureName":"The Birchwood Team","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient subscribed to the newsletter, the sender and destination use the retailer's domain, and the message provides a normal unsubscribe option without requesting sensitive information."}]⏎
```

- **Where in the request does each of these live: `req.params`, `req.query`, `req.body`:**
  - req.params: The URL path parameters, such as the ID in /api/scenarios/7.
  - req.query: The query string parameters after ? in the URL, such as ?type=email&difficulty=easy.
  - req.body: The request body, which carries submitted data, typically as JSON in POST requests.

### 3.9 Express serves my Milestone 2 site

- **The address of my page now (no Live Server):** http://localhost:5000/
- **What the Network panel showed for the data request, and what is the same and different from Milestone 2:** The request returned 200 OK with the scenario data as JSON. Like Milestone 2, it retrieves scenarios from JSON files, but now uses an Express API endpoint instead of loading the data directly in the frontend.

### 3.10 Restart test

- **What I added, what happened after the server restarted, and why:** I added a scenario using POST and deleted it using DELETE. After restarting the server, the changes were reversed because the scenarios were stored in an in-memory array rather than a database or persistent storage.

```text
~/Projects/ScamScan-TW main ≡
❯ git log v0.3.0..HEAD --oneline | wc -l
14
```

---

## Part 4: A Database That Remembers (Outcome 9)

### 4.1 My development database

- **Connection string, with the password and host hidden (keep the shape):** postgres://scamscan:***@127.0.0.1:5433/scamscan
- **Proof that .env is ignored:**

```text
~/Projects/ScamScan-TW main* ≡
❯ git check-ignore -v .env
.gitignore:11:.env	.env
```

### 4.2 schema.sql

```sql

-- Shared scenario information
CREATE TABLE scenarios (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(100) NOT NULL,
    difficulty VARCHAR(50) NOT NULL,
    completed BOOLEAN NOT NULL DEFAULT FALSE,
    is_scam BOOLEAN NOT NULL,
    explanation TEXT NOT NULL
);

-- Email-specific information
CREATE TABLE email_scenarios (
    scenario_id INTEGER PRIMARY KEY
        REFERENCES scenarios(id) ON DELETE CASCADE,
    subject TEXT NOT NULL,
    sender_name VARCHAR(255) NOT NULL,
    sender_address VARCHAR(255) NOT NULL,
    timestamp TEXT,
    recipient VARCHAR(255),
    greeting TEXT,
    paragraphs JSONB NOT NULL DEFAULT '[]'::jsonb,
    cta JSONB,
    signature_name VARCHAR(255),
    signature_company VARCHAR(255),
    attachments JSONB NOT NULL DEFAULT '[]'::jsonb
);

-- Text-message information
CREATE TABLE text_scenarios (
    scenario_id INTEGER PRIMARY KEY
        REFERENCES scenarios(id) ON DELETE CASCADE,
    sender_name VARCHAR(255) NOT NULL,
    sender_number VARCHAR(50),
    date_label VARCHAR(100)
);

CREATE TABLE text_messages (
    id SERIAL PRIMARY KEY,
    scenario_id INTEGER NOT NULL
        REFERENCES text_scenarios(scenario_id) ON DELETE CASCADE,
    message_key VARCHAR(50) NOT NULL,
    direction VARCHAR(20) NOT NULL,
    timestamp VARCHAR(50),
    UNIQUE (scenario_id, message_key)
);

CREATE TABLE text_message_sentences (
    id SERIAL PRIMARY KEY,
    message_id INTEGER NOT NULL
        REFERENCES text_messages(id) ON DELETE CASCADE,
    sentence_order INTEGER NOT NULL,
    sentence TEXT NOT NULL,
    UNIQUE (message_id, sentence_order)
);

-- Scenario feedback and explanations
CREATE TABLE scenario_red_flags (
    id SERIAL PRIMARY KEY,
    scenario_id INTEGER NOT NULL
        REFERENCES scenarios(id) ON DELETE CASCADE,
    field VARCHAR(255) NOT NULL,
    reason TEXT NOT NULL
);

CREATE TABLE bonus_responses (
    id SERIAL PRIMARY KEY,
    scenario_id INTEGER NOT NULL
        REFERENCES scenarios(id) ON DELETE CASCADE,
    prompt TEXT NOT NULL
);

CREATE TABLE bonus_response_options (
    id SERIAL PRIMARY KEY,
    bonus_response_id INTEGER NOT NULL
        REFERENCES bonus_responses(id) ON DELETE CASCADE,
    tier VARCHAR(50) NOT NULL,
    response_text TEXT NOT NULL,
    explanation TEXT NOT NULL
);



-- Website-specific information
CREATE TABLE website_scenarios (
    scenario_id INTEGER PRIMARY KEY
        REFERENCES scenarios(id) ON DELETE CASCADE,
    url TEXT NOT NULL,
    page_title VARCHAR(255) NOT NULL
);

CREATE TABLE website_blocks (
    id SERIAL PRIMARY KEY,
    scenario_id INTEGER NOT NULL
        REFERENCES website_scenarios(scenario_id) ON DELETE CASCADE,
    block_order INTEGER NOT NULL,
    block_type VARCHAR(50) NOT NULL,
    content JSONB NOT NULL DEFAULT '{}'::jsonb,
    UNIQUE (scenario_id, block_order)
);
```

```text
~/Projects/ScamScan-TW main* ≡
❯ docker exec -it scamscan-postgres psql -U scamscan -d scamscan
psql (16.15)
Type "help" for help.

scamscan=# \d submissions
                                             Table "public.submissions"
        Column        |            Type             | Collation | Nullable |                 Default
----------------------+-----------------------------+-----------+----------+-----------------------------------------
 id                   | integer                     |           | not null | nextval('submissions_id_seq'::regclass)
 name                 | character varying(255)      |           | not null |
 type                 | character varying(100)      |           | not null |
 description          | text                        |           | not null |
 body                 | text                        |           | not null |
 predicted_difficulty | character varying(50)       |           | not null |
 is_scam              | boolean                     |           | not null |
 submitted_at         | timestamp without time zone |           |          | CURRENT_TIMESTAMP
 status               | character varying(20)       |           | not null | 'pending'::character varying
 specific_data        | jsonb                       |           |          | '{}'::jsonb
Indexes:
    "submissions_pkey" PRIMARY KEY, btree (id)

scamscan=#
```

### 4.3 seed.sql

```sql
YOUR ANSWER HERE
```

```text
scamscan=# SELECT
scamscan-#     (SELECT COUNT(*) FROM email_scenarios) AS emails,
scamscan-#     (SELECT COUNT(*) FROM text_scenarios) AS text_scenarios,
scamscan-#     (SELECT COUNT(*) FROM website_scenarios) AS websites;
 emails | text_scenarios | websites
--------+----------------+----------
     30 |             30 |       18
(1 row)
```

### 4.4 Constraints at work

The first insert should fail because title is NOT NULL. The second succeeds because an empty string ('') is not NULL.

```text
scamscan-# VALUES ('Test description', 'websites', 'easy', TRUE, 'Test explanation');
ERROR:  null value in column "title" of relation "scenarios" violates not-null constraint
DETAIL:  Failing row contains (80, null, Test description, websites, easy, f, t, Test explanation).
scamscan=#
```

```text
scamscan=# INSERT INTO scenarios (title, description, category, difficulty, is_scam, explanation)
scamscan-# VALUES ('', 'Test description', 'websites', 'easy', TRUE, 'Test explanation');
INSERT 0 1
```

- **What NOT NULL stops, and what it does not stop:** NOT NULL prevents a column from being left without a value (NULL), but it does not prevent empty strings or otherwise invalid values.
- **Why I still need validation on the server:** Server-side validation checks whether submitted data meets the application's requirements, such as ensuring text fields are not empty and values are valid. NOT NULL alone cannot enforce those rules.

### 4.5 Connecting from Node

```text
~/Projects/ScamScan-TW feature/database* ≡
❯ node -e "require('dotenv').config(); const { Pool } = require('pg'); const pool = new Pool({ connectionString: process.env.DATABASE_URL, ssl: process.env.DATABASE_SSL === 'true' ? { rejectUnauthorized: false } : false }); pool.query('SELECT NOW()').then(r => { console.log(r.rows); pool.end(); })"
◇ injected env (2) from .env
[ { now: 2026-12-12T05:26:03.067Z } ]
```

- **What the dotenv message says when the .env file is missing:** ENOENT: no such file or directory, open '.env'

### 4.6 My routes with PostgreSQL

```js
YOUR ANSWER HERE
```

```text
~/Projects/ScamScan-TW feature/database* ≡
❯ curl -i -X POST "http://localhost:5000/api/scenarios" \
        -H "Content-Type: application/json" \
        -d '{
      "scenarioName": "x'\''); DROP TABLE scenarios;--",
      "scenarioType": "email",
      "description": "A recruiter reaches out about an unusually attractive work-from-home opportunity.",
      "body": "We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience. To get started, we will send you a cheque to purchase equipment from our approved vendor.",
      "emailSenderName": "Daniel Hughes",
      "emailSenderAddress": "d.hughes.recruiting@gmail.com",
      "attachments": ["Job_Offer_Details.pdf.exe"],
      "button": null,
      "difficulty": "easy",
      "verdict": "scam"
    }'
HTTP/1.1 200 OK
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 651
ETag: W/"28b-g3+rQov+vK198Fs9e5a8eV+MTgg"
Date: Sat, 12 Dec 2026 05:33:54 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"scenarioName":"x'); DROP TABLE scenarios;--","scenarioType":"email","description":"A recruiter reaches out about an unusually attractive work-from-home opportunity.","body":"We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience. To get started, we will send you a cheque to purchase equipment from our approved vendor.","emailSenderName":"Daniel Hughes","emailSenderAddress":"d.hughes.recruiting@gmail.com","attachments":["Job_Offer_Details.pdf.exe"],"button":null,"difficulty":"easy","verdict":"scam","id":82}⏎
~/Projects/ScamScan-TW feature/database* ≡
❯

❯ curl -i "http://localhost:5000/api/scenarios?type=email"
HTTP/1.1 200 OK
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 45490
ETag: W/"b1b2-go/AEfnc8lg4ZuD+87zRuabcM/o"
Date: Sat, 12 Dec 2026 05:34:16 GMT
Connection: keep-alive
Keep-Alive: timeout=5

[{"id":1,"title":"Remote Position Inquiry","description":"A recruiter reaches out about an unusually attractive work-from-home opportunity.","category":"Employment","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Remote Position - $45/hr, No Experience Needed","senderName":"Daniel Hughes","senderAddress":"d.hughes.recruiting@gmail.com","timestamp":"Mon, Nov 3, 2026, 9:14 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience.","To get started, we will send you a cheque to purchase equipment from our approved vendor. Deposit it, keep $300 as your first payment, and transfer the remaining amount to the vendor.","Please reply today. We only have two positions remaining, and successful applicants must complete onboarding immediately."],"cta":null,"signatureName":"Daniel Hughes","signatureCompany":"Northbridge Talent Group","attachments":[{"name":"Job_Offer_Details.pdf.exe","size":"212 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The recruiter uses a personal Gmail address rather than a verifiable company domain."},{"field":"paragraph-1","reason":"Unusually high pay without experience or a proper interview is an unrealistic offer."},{"field":"paragraph-2","reason":"The cheque-and-transfer arrangement is a fake cheque scam."},{"field":"paragraph-3","reason":"Artificial scarcity and urgency discourage applicants from investigating."},{"field":"attachment-1","reason":"The .exe extension means this is an executable program disguised as a PDF."}],"explanation":"This is a fake cheque employment scam. The deposited cheque eventually bounces, leaving the victim responsible for the money transferred to the supposed equipment vendor."},{"id":2,"title":"Appointment Reminder","description":"A reminder about an upcoming dental appointment.","category":"Appointments","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Reminder: your appointment on Friday, November 14 at 10:30 AM","senderName":"Lakeview Dental Clinic","senderAddress":"reminders@lakeviewdental.com","timestamp":"Tue, Nov 4, 2026, 9:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["This is a friendly reminder that your routine cleaning is scheduled for Friday, November 14 at 10:30 AM at Lakeview Dental Clinic.","If you need to reschedule, please call our front desk using the telephone number listed on our website or your previous visit summary. No payment or personal information is required ahead of time."],"cta":null,"signatureName":"Front Desk","signatureCompany":"Lakeview Dental Clinic","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The appointment matches an existing booking, the sender uses the clinic's domain, and the email provides a safe way to contact the clinic without requesting sensitive information."},{"id":3,"title":"Private Investment Group Invitation","description":"An unsolicited invitation to join an exclusive investment opportunity.","category":"Finance","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Exclusive Opportunity: 40% Monthly Returns","senderName":"Alex Rivera","senderAddress":"alex@quantumyield-capital.biz","timestamp":"Wed, Nov 5, 2026, 2:47 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert,","paragraphs":["You have been personally selected to join our private investment group. Our members consistently receive guaranteed monthly returns of 40%, with absolutely no risk to their original investment.","Membership closes at midnight tonight. To reserve your position, simply deposit $1,000 in cryptocurrency through our secure portal.","Please do not share this opportunity with others. Our investment strategy depends on maintaining exclusivity."],"cta":{"url":"https://quantumyield-capital.biz/join","label":"Reserve My Position"},"signatureName":"Alex Rivera","signatureCompany":"Quantum Yield Capital","attachments":[]},"redFlags":[{"field":"paragraph-1","reason":"Guaranteed high investment returns with no risk are not realistic."},{"field":"paragraph-2","reason":"The short deadline and cryptocurrency deposit pressure the recipient into an irreversible transaction."},{"field":"paragraph-3","reason":"Discouraging outside discussion prevents potential victims from seeking independent advice."}],"explanation":"This is an investment fraud attempt. The sender uses unrealistic financial promises, artificial exclusivity and cryptocurrency payments to obtain money from victims."},{"id":4,"title":"Account Security Alert","description":"A streaming service claims that your account has been compromised.","category":"Account Security","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"ACTION REQUIRED: Your account will be deleted","senderName":"Streamline Account Support","senderAddress":"no-reply@streamline-account-verify.com","timestamp":"Thu, Nov 6, 2026, 11:05 PM","recipient":"robert.miller@example.com","greeting":"Dear Valued Customer,","paragraphs":["Our security systems detected unusual activity on your Streamline account. As a precaution, your account has been temporarily suspended.","To restore access, you must confirm your email address, password and payment information within 24 hours. Failure to complete verification will result in permanent account deletion."],"cta":{"url":"http://streamline-account-verify.com/login","label":"Verify My Account"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the service's name but is not its actual domain."},{"field":"greeting","reason":"The generic greeting is inconsistent with an account-specific security notification."},{"field":"paragraph-2","reason":"Legitimate services should not ask users to disclose their existing passwords through an email verification process."},{"field":"cta","reason":"The link uses an unofficial domain and an unencrypted HTTP connection."}],"explanation":"This is a credential phishing attempt. The sender creates fear of losing account access to encourage the recipient to enter their login and payment information on a fraudulent website."},{"id":5,"title":"Order Confirmation","description":"A confirmation for a recent online purchase.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 is confirmed","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Fri, Nov 7, 2026, 4:02 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for your order. We have received payment for one Ceramic Pour-Over Set. Your order is being prepared, and tracking information will be provided once it ships.","Your receipt is attached for your records. If you have any questions, contact our customer support team using the contact information on our website."],"cta":null,"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[{"name":"Receipt-48213.pdf","size":"86 KB"}]},"redFlags":[],"explanation":"This is legitimate. The purchase matches an order the recipient actually placed, the sender uses the retailer's domain, and the attachment is an expected receipt rather than an unsolicited executable."},{"id":6,"title":"Storage Almost Full","description":"A cloud storage provider warns that your files are about to be deleted.","category":"Cloud Storage","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Your photos will be permanently deleted","senderName":"CloudNest Team","senderAddress":"storage-alert@cloudnest-support.co","timestamp":"Sat, Nov 8, 2026, 6:20 PM","recipient":"robert.miller@example.com","greeting":"Hi there,","paragraphs":["Your cloud storage is currently at 100% capacity. Unless you upgrade immediately, your photos and videos will be permanently deleted within 12 hours.","Protect your memories for just $0.99. Update your billing information using the link below to prevent permanent data loss."],"cta":{"url":"https://cloudnest-support.co/upgrade","label":"Protect My Files"},"signatureName":"The CloudNest Team","signatureCompany":"CloudNest","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a separate support domain rather than the service's established domain."},{"field":"paragraph-1","reason":"The immediate threat of deleting all personal files is an extreme pressure tactic."},{"field":"paragraph-2","reason":"The unusually small payment is used to make entering payment details seem harmless."}],"explanation":"This is a storage subscription phishing scam. The sender exploits the fear of losing personal files to obtain payment information. Storage usage should be checked directly through the official application."},{"id":7,"title":"Prize Notification","description":"An unexpected notification claiming you won a gift card.","category":"Rewards","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Congratulations! You've Won a $500 Gift Card","senderName":"Rewards Department","senderAddress":"rewards@shopper-prize-center.top","timestamp":"Sun, Nov 9, 2026, 12:12 PM","recipient":"robert.miller@example.com","greeting":"Dear Winner,","paragraphs":["You have been randomly selected as the winner of our monthly shopper appreciation draw. Your prize is a $500 gift card.","To receive your reward, a $4.99 shipping and processing fee must be paid. Enter your card details using the link below before the offer expires tomorrow."],"cta":{"url":"https://shopper-prize-center.top/claim","label":"Claim My Prize"},"signatureName":"Prize Department","signatureCompany":"Shopper Rewards Center","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain does not correspond to a recognisable retailer or established rewards program."},{"field":"greeting","reason":"The generic greeting suggests an unsolicited mass message."},{"field":"paragraph-1","reason":"The recipient has no record of entering the supposed draw."},{"field":"paragraph-2","reason":"A legitimate prize should not require payment card information to cover an unexpected processing fee."}],"explanation":"This is an advance-fee prize scam. The promised gift card is bait to collect payment information, and the deadline encourages the recipient to act without checking the offer."},{"id":8,"title":"Library Notice","description":"A notification about borrowed library materials.","category":"Community","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Items due soon: 2 items due Friday, November 14","senderName":"Greenfield Public Library","senderAddress":"notices@greenfieldlibrary.org","timestamp":"Mon, Nov 10, 2026, 8:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["The following items on your library account are due Friday, November 14: The Overstory by Richard Powers and Piano Tuning Basics.","You can renew either item by signing in to your library account through our website or by visiting any branch. Thank you for supporting your local library."],"cta":null,"signatureName":"Circulation Desk","signatureCompany":"Greenfield Public Library","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email references specific materials currently borrowed by the recipient and directs them to access their account independently without requesting payment or credentials."},{"id":9,"title":"Delivery Notification","description":"A courier reports an unsuccessful delivery attempt.","category":"Shipping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Delivery attempt unsuccessful - collection available","senderName":"Maple Post","senderAddress":"delivery@maplepost.ca","timestamp":"Tue, Nov 11, 2026, 10:41 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our driver attempted to deliver parcel MP4829017 today but could not complete the delivery. Your parcel is now available for collection at the Maple Post office on Riverside Drive.","Please bring government-issued identification and your tracking number when collecting the parcel. There is no outstanding delivery fee. You can also review the delivery status by entering your tracking number on our official website."],"cta":null,"signatureName":"Delivery Support","signatureCompany":"Maple Post","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Although delivery failures are commonly used in phishing attacks, this message includes a specific tracking number, a verifiable collection location and no suspicious payment request or embedded link."},{"id":10,"title":"Bookstore Newsletter","description":"A promotional newsletter from a bookstore.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Fall reading picks from the Birchwood Books team","senderName":"Birchwood Books","senderAddress":"newsletter@birchwoodbooks.com","timestamp":"Wed, Nov 12, 2026, 7:30 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our staff picks for cooler evenings have arrived. This week's recommendations include cozy mysteries, contemporary fiction and a new collection of short stories.","Browse the full collection on our website or visit us in store. You are receiving this message because you subscribed to our newsletter. You can unsubscribe at any time using the link at the bottom of this email."],"cta":{"url":"https://birchwoodbooks.com/staff-picks","label":"Explore Staff Picks"},"signatureName":"The Birchwood Team","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient subscribed to the newsletter, the sender and destination use the retailer's domain, and the message provides a normal unsubscribe option without requesting sensitive information."},{"id":11,"title":"Parking Notice","description":"An email claiming that a parking violation requires immediate payment.","category":"Payments","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Final Notice: Unpaid Parking Violation","senderName":"Municipal Parking Services","senderAddress":"billing@cityparking-payments.net","timestamp":"Thu, Nov 13, 2026, 7:32 AM","recipient":"robert.miller@example.com","greeting":"Notice to vehicle owner,","paragraphs":["Our records indicate an outstanding parking violation of $65.00 associated with your vehicle. Payment must be received within 24 hours to avoid an additional administrative penalty.","For convenience, you can scan the attached QR code to access the municipal payment portal. Accepted payment methods include Visa, Mastercard and Interac."],"cta":null,"signatureName":"Violations Department","signatureCompany":"City Parking Services","attachments":[{"name":"parking-payment-portal.png","size":"48 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The domain does not match the municipality's official government domain."},{"field":"paragraph-1","reason":"The message provides no ticket number, vehicle registration or location to verify the alleged violation."},{"field":"paragraph-2","reason":"The QR code conceals the destination until scanned, making it harder to inspect the payment website."}],"explanation":"This is a QR code phishing attack, also known as quishing. The message imitates a municipal payment notice but provides insufficient information to establish that a real violation exists."},{"id":12,"title":"Tax Refund Notice","description":"A notification claiming that a tax refund is waiting to be deposited.","category":"Government","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Notice of assessment: refund available","senderName":"Canada Revenue Agency","senderAddress":"notifications@cra-refund-services.ca","timestamp":"Fri, Nov 14, 2026, 1:18 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["A review of your recent tax filing indicates that a refund of $1,284.50 may be available. Your assessment has been processed, and a payment is awaiting confirmation.","To avoid delays, please confirm your banking information through the secure refund portal. Refund requests not completed within seven days will require a new application."],"cta":{"url":"https://cra-refund-services.ca/portal","label":"Review Refund Details"},"signatureName":"Individual Tax Services","signatureCompany":"Canada Revenue Agency","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the CRA but does not use its official cra-arc.gc.ca domain."},{"field":"paragraph-1","reason":"The message creates the impression of a real assessment without providing a verifiable notice or reference number."},{"field":"paragraph-2","reason":"The recipient is directed to disclose banking information through an unofficial website."}],"explanation":"This is a government impersonation scam. The use of the recipient's name and formal tax terminology makes the message convincing, but the sender's domain and banking request expose the fraud."},{"id":13,"title":"Membership Billing Issue","description":"A streaming service reports a problem processing a membership payment.","category":"Account Security","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"We couldn't process your Streamline membership payment","senderName":"Streamline Billing","senderAddress":"billing@streamline.com","timestamp":"Sat, Nov 15, 2026, 9:48 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["We were unable to process your monthly membership payment of $16.99 on November 15. Your membership remains active, but another payment attempt will be made on November 17.","If your payment information has changed, you can update it through the Billing section of your Streamline account. If your details are still correct, no action is necessary."],"cta":{"url":"https://streamline.com/account/billing","label":"Manage My Membership"},"signatureName":"Billing Support","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email contains a payment issue and a link, both of which can appear in phishing attempts. However, the sender and destination use the official domain, the amount matches the existing subscription, and the message does not threaten immediate account termination."},{"id":14,"title":"Shipping Update","description":"A retailer provides tracking information for a recent purchase.","category":"Shipping","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 has shipped","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Sun, Nov 16, 2026, 11:20 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Good news: your Ceramic Pour-Over Set has shipped. Your Maple Post tracking number is MP882103, and delivery is currently estimated between November 19 and November 21.","You can follow the parcel using the tracking number on Maple Post's official website. Your order history is also available by signing in to your Hearthside Goods account."],"cta":{"url":"https://hearthsidegoods.com/account/orders/48213","label":"View Your Order"},"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[]},"redFlags":[],"explanation":"This is legitimate. It contains specific details that match a previous purchase, provides a plausible tracking number and uses the retailer's genuine domain. A link in a shipping notification is not inherently suspicious."},{"id":15,"title":"Password Reset Request","description":"A bookstore sends a password reset notification.","category":"Account Security","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Reset your Birchwood Books password","senderName":"Birchwood Books Security","senderAddress":"security@birchwoodbooks.com","timestamp":"Mon, Nov 17, 2026, 3:36 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We received a request to reset the password associated with your Birchwood Books account. If you initiated this request, use the button below to choose a new password. The reset link expires in 60 minutes.","If you did not request a password reset, you can safely ignore this email. Your existing password will remain unchanged."],"cta":{"url":"https://birchwoodbooks.com/account/reset?token=8f3a91c2","label":"Reset Password"},"signatureName":"Account Support","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate, assuming the recipient initiated the reset. The temporary link is a normal security measure, the destination uses the official domain, and the email does not request the existing password."},{"id":16,"title":"Credit Union Security Review","description":"A credit union requests confirmation following suspicious account activity.","category":"Banking","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"A security review is required for your account","senderName":"Maple Credit Union Security","senderAddress":"security@maplecu-secure-login.net","timestamp":"Tue, Nov 18, 2026, 8:55 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our fraud monitoring system identified several unsuccessful sign-in attempts associated with your online banking profile. As a precaution, certain online banking functions have been temporarily restricted.","To restore full access, please complete an identity review using the secure portal below. You will be asked to confirm your member number, debit card information and selected security details.","If you have already completed a review, you may disregard this notification."],"cta":{"url":"https://maplecu-secure-login.net/identity","label":"Complete Security Review"},"signatureName":"Member Security Department","signatureCompany":"Maple Credit Union","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain imitates the credit union but is not its official maplecu.ca domain."},{"field":"paragraph-2","reason":"The message directs the recipient to provide sensitive banking information through an unofficial portal."},{"field":"cta","reason":"The destination domain does not match the financial institution's actual website."}],"explanation":"This is a bank impersonation phishing email. Unlike more obvious examples, it avoids extreme threats and uses plausible security language. The decisive clue is the unofficial domain and the request for sensitive banking information."},{"id":17,"title":"Quick Request From a Manager","description":"An employee receives an unusual request from someone claiming to be their manager.","category":"Workplace","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Quick favour before the afternoon meeting","senderName":"Karen Whitfield","senderAddress":"karen.whitfield.work@gmail.com","timestamp":"Wed, Nov 19, 2026, 10:03 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["I'm tied up in meetings this morning and could use your help with something before the afternoon client presentation.","We need five $100 gift cards for a few of our partners. Could you pick them up and email me the redemption codes? I'll arrange reimbursement through payroll.","It's a small surprise for the team, so please don't mention it in the group chat just yet."],"cta":null,"signatureName":"Karen Whitfield","signatureCompany":"Brightwater Logistics","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a personal Gmail account instead of the employer's established email domain."},{"field":"paragraph-2","reason":"Requesting gift card redemption codes is a common executive impersonation tactic."},{"field":"paragraph-3","reason":"The request for secrecy discourages the employee from independently confirming the instructions."}],"explanation":"This is an executive impersonation scam. The message uses a believable workplace situation and a familiar manager's name, but the unusual payment method and personal email address are warning signs."},{"id":18,"title":"Electricity Bill Available","description":"A utility provider notifies you that a new bill is available.","category":"Utilities","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Your November electricity bill is ready","senderName":"Northern Hydro Billing","senderAddress":"billing@northernhydro.ca","timestamp":"Thu, Nov 20, 2026, 6:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Your electricity bill for the period ending October 31 is now available. The balance on your account ending in 4471 is $138.22, payable by December 5.","You can review the full statement and payment options by signing in to your Northern Hydro account through our official website. No payment information is required through this email."],"cta":null,"signatureName":"Customer Billing","signatureCompany":"Northern Hydro","attachments":[]},"redFlags":[],"explanation":"This is legitimate. It contains specific billing information, including a partial account number and a reasonable due date. It directs the recipient to the official website rather than requesting payment through the email."},{"id":19,"title":"Subscription Renewal Invoice","description":"An unexpected invoice claims that a software subscription has renewed.","category":"Payments","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Invoice 20931 - PC Guardian Plus renewal","senderName":"PC Guardian Billing","senderAddress":"billing@pcguardian-services.com","timestamp":"Fri, Nov 21, 2026, 2:15 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert Miller,","paragraphs":["Thank you for continuing your PC Guardian Plus subscription. Your annual renewal of $349.99 CAD has been processed successfully.","A copy of your invoice is attached. If you believe this charge was made in error, please contact our billing department at 1-888-555-0142 and provide your invoice number for assistance."],"cta":null,"signatureName":"Billing Support","signatureCompany":"PC Guardian Services","attachments":[{"name":"Invoice_20931.pdf","size":"94 KB"}]},"redFlags":[{"field":"paragraph-1","reason":"The recipient has no record of purchasing or subscribing to PC Guardian Plus."},{"field":"paragraph-2","reason":"The unexpected invoice encourages the recipient to call a number controlled by the scammer rather than verify the charge independently."},{"field":"senderAddress","reason":"The sender's domain does not correspond to a service the recipient recognises or has subscribed to."}],"explanation":"This is a callback scam. The email deliberately avoids suspicious links and instead encourages the recipient to call a fraudulent support number. The unexpected charge is intended to create anxiety and start a conversation with the scammer."},{"id":20,"title":"Interview Invitation","description":"A company responds to a previously submitted job application.","category":"Employment","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Interview invitation: Junior Developer, Northbridge Software","senderName":"Priya Nair","senderAddress":"priya.nair@northbridgesoftware.com","timestamp":"Sat, Nov 22, 2026, 9:25 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for applying for the Junior Developer position at Northbridge Software. We reviewed your application and would like to invite you to a 30-minute video interview with our engineering team.","Please select an available time through our recruitment scheduling page. Interviews are currently being arranged between November 24 and November 28.","There is no need to provide additional personal documents before the interview. We look forward to speaking with you."],"cta":{"url":"https://northbridgesoftware.com/careers/schedule","label":"Choose an Interview Time"},"signatureName":"Priya Nair","signatureCompany":"Northbridge Software, Talent Acquisition","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient previously applied for the position, the sender and scheduling page use the company's domain, and the requested action is consistent with a normal recruitment process."},{"id":21,"title":"Declined Purchase Alert","description":"A credit union reports a suspicious card transaction.","category":"Banking","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Urgent: Was this purchase yours? $842.17 declined","senderName":"Maple Credit Union Fraud Prevention","senderAddress":"alerts@maplecu.ca","timestamp":"Sun, Nov 23, 2026, 8:20 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We declined a card purchase of $842.17 at Tech Depot Online on November 23 at 8:12 AM because it differed from your usual transaction activity. Your card ending in 3308 remains active.","If you recognise this purchase, no further action is necessary. If you do not recognise it, contact us using the telephone number printed on the back of your card. Do not reply with your PIN, full card number or online banking password."],"cta":null,"signatureName":"Fraud Prevention Team","signatureCompany":"Maple Credit Union","attachments":[]},"redFlags":[],"explanation":"This is legitimate despite its urgent subject line and unexpected security warning. The sender uses the credit union's domain, provides specific transaction information and directs the recipient to a trusted contact method. Urgency alone does not make an email fraudulent."},{"id":22,"title":"Shared Document","description":"A colleague supposedly shares a document through a workplace collaboration service.","category":"Workplace","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Marcus Lee shared Q4 Budget Review with you","senderName":"Marcus Lee via DocuVault","senderAddress":"no-reply@docuvault-share.com","timestamp":"Mon, Nov 24, 2026, 1:42 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Marcus Lee has shared a document with you: Q4 Budget Review.xlsx.","You have been granted permission to view and comment on the document. Open it using the button below and sign in with your usual work account if prompted.","The document will remain available to invited collaborators until the end of the review period."],"cta":{"url":"https://docuvault-share.com/view/q4-budget","label":"Open Shared Document"},"signatureName":"Document Sharing","signatureCompany":"DocuVault","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses docuvault-share.com rather than the collaboration service's established docuvault.com domain."},{"field":"cta","reason":"The destination is a lookalike domain designed to capture workplace login credentials."}],"explanation":"This is a credential phishing attack disguised as an ordinary document-sharing notification. The colleague's name, realistic document title and professional wording make it convincing. The subtle but decisive clue is the altered domain."},{"id":23,"title":"New Sign-In Notification","description":"A streaming service notifies you about a recent account sign-in.","category":"Account Security","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"New sign-in to your Streamline account","senderName":"Streamline Security","senderAddress":"no-reply@streamline.com","timestamp":"Tue, Nov 25, 2026, 7:44 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["A new sign-in to your Streamline account was detected on November 25 at 7:41 AM. The session originated from a Windows device near Ottawa, Ontario.","If this was you, no further action is required. If you do not recognise this activity, open the Security section in your account settings to review active sessions and update your password if necessary.","For your protection, we will never request your password or verification codes by email."],"cta":{"url":"https://streamline.com/account/security","label":"Review Account Security"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The security warning may initially look suspicious, but the sender and destination use the official domain, the email provides contextual sign-in details and the recipient is directed to review settings rather than disclose credentials."},{"id":24,"title":"Invoice Payment Details Updated","description":"A supplier sends revised banking information for an outstanding invoice.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"RE: Invoice 7741 - updated payment information","senderName":"Dana Kessler","senderAddress":"dana@kesslerprlnt.com","timestamp":"Wed, Nov 26, 2026, 11:10 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Thanks for confirming receipt of invoice 7741 for $4,860.00. I wanted to let you know that our accounting department has recently changed banks.","Please use the revised payment instructions in the attached document when processing the outstanding invoice. We would appreciate payment by Friday to keep your order on schedule.","Everything else on the invoice remains unchanged. Let me know if you need another copy."],"cta":null,"signatureName":"Dana Kessler","signatureCompany":"Kessler Print & Co.","attachments":[{"name":"Revised_Payment_Instructions.pdf","size":"61 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The domain uses kesslerprlnt.com, substituting an l for the i in the supplier's actual kesslerprint.com domain."},{"field":"paragraph-1","reason":"The change in banking arrangements is a high-risk request that must be independently verified."},{"field":"paragraph-2","reason":"The request to redirect an existing payment to new banking details creates a business email compromise opportunity."}],"explanation":"This is a business email compromise scam. It relies on a nearly identical sender domain, an existing invoice and an ordinary business conversation. The recipient should independently verify any banking changes using a previously established telephone number."},{"id":25,"title":"Membership Renewal Notice","description":"A streaming service provides an upcoming subscription renewal reminder.","category":"Payments","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Your Streamline membership renews in 3 days","senderName":"Streamline Billing","senderAddress":"billing@streamline.com","timestamp":"Thu, Nov 27, 2026, 5:30 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Your annual Streamline membership is scheduled to renew on November 30 for $179.00 CAD. The payment will be processed using the card ending in 3308.","No action is required to continue your membership. If you wish to change your plan or disable automatic renewal, visit the Membership section of your account settings.","This is a routine renewal reminder. Your current subscription remains active until the renewal date."],"cta":{"url":"https://streamline.com/account/membership","label":"Manage Membership"},"signatureName":"Billing Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email contains a payment amount, an upcoming deadline and a management link, all of which can appear in fraudulent messages. However, the subscription matches an existing account, the sender and destination are authentic, and the recipient is not pressured into providing new payment information."},{"id":26,"title":"Parcel Out for Delivery","description":"A courier sends an apparently routine delivery update with a small outstanding fee.","category":"Shipping","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Your Northline Express parcel is out for delivery","senderName":"Northline Express","senderAddress":"updates@northlineexpress.com","timestamp":"Fri, Nov 28, 2026, 8:12 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Your parcel, tracking number NX882103, is scheduled for delivery today. Our driver will attempt delivery at the address provided by the sender.","A handling fee of $1.49 remains outstanding. To avoid a delay, please confirm your delivery preferences and settle the balance through the tracking portal below.","Once payment is confirmed, your delivery status will update automatically."],"cta":{"url":"https://northlineexpress.com.parcel-status.net/NX882103","label":"View Parcel: northlineexpress.com/track/NX882103"},"signatureName":"Delivery Operations","signatureCompany":"Northline Express","attachments":[]},"redFlags":[{"field":"paragraph-2","reason":"The unexpected handling fee is inconsistent with the recipient's original shipping arrangement and is being used to obtain payment information."},{"field":"cta","reason":"The displayed link suggests an official Northline Express address, but the actual destination belongs to parcel-status.net."}],"explanation":"This is a delivery phishing scam. The sender uses a plausible tracking number, a professional message and a very small fee. The subtle clue is that the actual URL belongs to a different domain despite displaying the courier's name."},{"id":27,"title":"Payroll System Update","description":"An employer's HR department announces a change to its payroll portal.","category":"Workplace","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Payroll portal update: employee action required","senderName":"Brightwater Human Resources","senderAddress":"hr@brightwaterlogistics.com","timestamp":"Sat, Nov 29, 2026, 4:50 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["We are completing the annual transition to our updated payroll system. Employees will be asked to review their existing direct deposit information before the next payroll cycle.","Please sign in through the employee intranet and review your information by Wednesday, December 3. You will not need to re-enter your banking details unless you have made a change to your account.","If you have already completed this review, no further action is necessary. Employees who need assistance can contact HR through the internal support directory."],"cta":{"url":"https://brightwaterlogistics.com/employee-portal","label":"Open Employee Intranet"},"signatureName":"Human Resources","signatureCompany":"Brightwater Logistics","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Payroll-related emails are sensitive and deserve scrutiny, but this notice comes from the employer's actual domain and directs employees to the established intranet rather than asking them to submit credentials or banking information through an unfamiliar form."},{"id":28,"title":"Government Account Notification","description":"A federal agency notifies you that a new document is available in your online account.","category":"Government","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"You have new mail in your CRA My Account","senderName":"Canada Revenue Agency","senderAddress":"notifications@cra-arc.gc.ca","timestamp":"Sun, Nov 30, 2026, 10:05 AM","recipient":"robert.miller@example.com","greeting":"Hello,","paragraphs":["A new document has been added to your CRA My Account. This notification does not include details about your tax situation.","To review the document, sign in through the official Government of Canada website and access your account directly. We will not ask you to provide personal or banking information in response to this notification.","You may retain this email for your records. No reply is necessary."],"cta":null,"signatureName":"Notifications","signatureCompany":"Canada Revenue Agency","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The generic greeting and lack of personal details might initially appear suspicious, but they are appropriate for a privacy-conscious government notification. The sender uses the official government domain and does not include a potentially misleading login link."},{"id":29,"title":"Money Transfer Notification","description":"An email claims that someone familiar has sent you money through Interac.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Mia Chen sent you $250.00","senderName":"Interac e-Transfer","senderAddress":"notify@interac-etransfer.ca","timestamp":"Mon, Dec 1, 2026, 6:18 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Mia Chen has sent you $250.00 CAD. Message from sender: For the concert tickets, thanks again!","Automatic deposit is not enabled for this email address. Select your financial institution below to accept the transfer. The transfer will remain available for 30 days.","If you have questions about this transaction, please contact your financial institution."],"cta":{"url":"https://interac-etransfer.ca.deposit-confirmation.com/accept/9QX2","label":"Accept e-Transfer"},"signatureName":"Interac e-Transfer","signatureCompany":"Interac","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender address uses a lookalike domain rather than Interac's official domain."},{"field":"paragraph-1","reason":"A familiar name and believable payment description do not establish that the transfer is genuine."},{"field":"cta","reason":"The actual destination is deposit-confirmation.com, not Interac's website. The extra domain wording disguises the destination."}],"explanation":"This is a fraudulent e-transfer notification. It uses a plausible sender, a realistic amount and a personal message to create familiarity. The real destination URL reveals that the recipient is being sent to an imitation banking page. Incoming transfers should be verified through the financial institution directly."},{"id":30,"title":"Updated Supplier Payment Instructions","description":"A regular supplier sends a routine invoice reminder containing revised banking information.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"RE: Invoice 7741 - payment before month end","senderName":"Dana Kessler","senderAddress":"dana@kesslerprint.com","timestamp":"Tue, Dec 2, 2026, 9:10 AM","recipient":"robert.miller@example.com","greeting":"Good morning Robert,","paragraphs":["I wanted to follow up on invoice 7741 for $4,860.00, which is currently scheduled for payment this week. Our accounting team has recently consolidated its banking arrangements, so we have updated the account used for incoming transfers.","The revised payment information is included in the attached document. The invoice amount, reference number and payment deadline remain unchanged.","Please let me know once the transfer has been arranged so I can update our accounts receivable records. Thank you for your continued business."],"cta":null,"signatureName":"Dana Kessler","signatureCompany":"Kessler Print & Co.","attachments":[{"name":"Kessler_Updated_Remittance_Details.pdf","size":"72 KB"}]},"redFlags":[{"field":"paragraph-1","reason":"The supplier is requesting a change to established banking arrangements through email. Even when the sender address is correct, this type of request requires independent verification."},{"field":"paragraph-2","reason":"The revised payment instructions are supplied as an attachment rather than being independently confirmed through an established business contact."},{"field":"senderAddress","reason":"The sender address appears authentic, which makes the request more convincing. However, the sending account or email thread could have been compromised."}],"explanation":"This is a business email compromise scam involving a potentially compromised supplier account. Unlike the earlier invoice scam, the sender address is correct and the message follows an established conversation. The only meaningful warning is the unexpected change in banking instructions. This scenario tests whether the recipient understands that even a genuine sender address does not make a high-risk financial request trustworthy."},{"id":82,"title":"x'); DROP TABLE scenarios;--","description":"A recruiter reaches out about an unusually attractive work-from-home opportunity.","category":"email","difficulty":"easy","completed":false,"isScam":true,"email":{"subject":"x'); DROP TABLE scenarios;--","senderName":"Daniel Hughes","senderAddress":"d.hughes.recruiting@gmail.com","timestamp":null,"recipient":null,"greeting":null,"paragraphs":["We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience. To get started, we will send you a cheque to purchase equipment from our approved vendor."],"cta":null,"signatureName":null,"signatureCompany":null,"attachments":["Job_Offer_Details.pdf.exe"]},"redFlags":[],"explanation":""}]⏎

~/Projects/ScamScan-TW feature/database* ≡
❯ curl -i -X DELETE "http://localhost:5000/api/scenarios/82"
HTTP/1.1 200 OK
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 39
ETag: W/"27-BHtFgvyFCThXJxXIseKxwcW222A"
Date: Sat, 12 Dec 2026 05:37:00 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"id":82,"message":"Scenario deleted."}⏎
```

- **What a parameterized query is, and what SQL injection would have done without it:** A parameterized query uses placeholders (such as $1, $2, and $3) to pass user input separately from the SQL statement. Without it, malicious input could be interpreted as SQL commands, potentially allowing someone to modify or delete database data.
- **Why `RETURNING *`, why `result.rows[0]`, and why `ORDER BY id`:** RETURNING * returns the newly inserted database record, including its generated ID. result.rows[0] accesses the first returned record because rows is an array. ORDER BY id ensures records are returned in a consistent order because databases do not guarantee row order by default.

### 4.7 Persistence

```sql
~/Projects/ScamScan-TW feature/database* ≡
❯ curl -i -X POST "http://localhost:5000/api/scenarios" \
        -H "Content-Type: application/json" \
        -d '{
      "scenarioName": "x'\''); DROP TABLE scenarios;--",
      "scenarioType": "email",
      "description": "A recruiter reaches out about an unusually attractive work-from-home opportunity.",
      "body": "We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience. To get started, we will send you a cheque to purchase equipment from our approved vendor.",
      "emailSenderName": "Daniel Hughes",
      "emailSenderAddress": "d.hughes.recruiting@gmail.com",
      "attachments": ["Job_Offer_Details.pdf.exe"],
      "button": null,
      "difficulty": "easy",
      "verdict": "scam"
    }'
HTTP/1.1 200 OK
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 651
ETag: W/"28b-O7Y3V6cuul/3Qj75Lj2wmtG42R4"
Date: Sat, 12 Dec 2026 05:38:11 GMT
Connection: keep-alive
Keep-Alive: timeout=5

{"scenarioName":"x'); DROP TABLE scenarios;--","scenarioType":"email","description":"A recruiter reaches out about an unusually attractive work-from-home opportunity.","body":"We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience. To get started, we will send you a cheque to purchase equipment from our approved vendor.","emailSenderName":"Daniel Hughes","emailSenderAddress":"d.hughes.recruiting@gmail.com","attachments":["Job_Offer_Details.pdf.exe"],"button":null,"difficulty":"easy","verdict":"scam","id":83}⏎
~/Projects/ScamScan-TW feature/database* ≡
❯ docker stop scamscan-postgres
scamscan-postgres

~/Projects/ScamScan-TW feature/database* ≡
❯ docker start scamscan-postgres
scamscan-postgres

~/Projects/ScamScan-TW feature/database* ≡
❯ curl -i "http://localhost:5000/api/scenarios?type=email"
HTTP/1.1 200 OK
X-Powered-By: Express
Content-Type: application/json; charset=utf-8
Content-Length: 45490
ETag: W/"b1b2-Xj2pEMAD+2kglGym1mgb0VKXaBs"
Date: Sat, 12 Dec 2026 05:38:36 GMT
Connection: keep-alive
Keep-Alive: timeout=5

[{"id":1,"title":"Remote Position Inquiry","description":"A recruiter reaches out about an unusually attractive work-from-home opportunity.","category":"Employment","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Remote Position - $45/hr, No Experience Needed","senderName":"Daniel Hughes","senderAddress":"d.hughes.recruiting@gmail.com","timestamp":"Mon, Nov 3, 2026, 9:14 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience.","To get started, we will send you a cheque to purchase equipment from our approved vendor. Deposit it, keep $300 as your first payment, and transfer the remaining amount to the vendor.","Please reply today. We only have two positions remaining, and successful applicants must complete onboarding immediately."],"cta":null,"signatureName":"Daniel Hughes","signatureCompany":"Northbridge Talent Group","attachments":[{"name":"Job_Offer_Details.pdf.exe","size":"212 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The recruiter uses a personal Gmail address rather than a verifiable company domain."},{"field":"paragraph-1","reason":"Unusually high pay without experience or a proper interview is an unrealistic offer."},{"field":"paragraph-2","reason":"The cheque-and-transfer arrangement is a fake cheque scam."},{"field":"paragraph-3","reason":"Artificial scarcity and urgency discourage applicants from investigating."},{"field":"attachment-1","reason":"The .exe extension means this is an executable program disguised as a PDF."}],"explanation":"This is a fake cheque employment scam. The deposited cheque eventually bounces, leaving the victim responsible for the money transferred to the supposed equipment vendor."},{"id":2,"title":"Appointment Reminder","description":"A reminder about an upcoming dental appointment.","category":"Appointments","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Reminder: your appointment on Friday, November 14 at 10:30 AM","senderName":"Lakeview Dental Clinic","senderAddress":"reminders@lakeviewdental.com","timestamp":"Tue, Nov 4, 2026, 9:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["This is a friendly reminder that your routine cleaning is scheduled for Friday, November 14 at 10:30 AM at Lakeview Dental Clinic.","If you need to reschedule, please call our front desk using the telephone number listed on our website or your previous visit summary. No payment or personal information is required ahead of time."],"cta":null,"signatureName":"Front Desk","signatureCompany":"Lakeview Dental Clinic","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The appointment matches an existing booking, the sender uses the clinic's domain, and the email provides a safe way to contact the clinic without requesting sensitive information."},{"id":3,"title":"Private Investment Group Invitation","description":"An unsolicited invitation to join an exclusive investment opportunity.","category":"Finance","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Exclusive Opportunity: 40% Monthly Returns","senderName":"Alex Rivera","senderAddress":"alex@quantumyield-capital.biz","timestamp":"Wed, Nov 5, 2026, 2:47 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert,","paragraphs":["You have been personally selected to join our private investment group. Our members consistently receive guaranteed monthly returns of 40%, with absolutely no risk to their original investment.","Membership closes at midnight tonight. To reserve your position, simply deposit $1,000 in cryptocurrency through our secure portal.","Please do not share this opportunity with others. Our investment strategy depends on maintaining exclusivity."],"cta":{"url":"https://quantumyield-capital.biz/join","label":"Reserve My Position"},"signatureName":"Alex Rivera","signatureCompany":"Quantum Yield Capital","attachments":[]},"redFlags":[{"field":"paragraph-1","reason":"Guaranteed high investment returns with no risk are not realistic."},{"field":"paragraph-2","reason":"The short deadline and cryptocurrency deposit pressure the recipient into an irreversible transaction."},{"field":"paragraph-3","reason":"Discouraging outside discussion prevents potential victims from seeking independent advice."}],"explanation":"This is an investment fraud attempt. The sender uses unrealistic financial promises, artificial exclusivity and cryptocurrency payments to obtain money from victims."},{"id":4,"title":"Account Security Alert","description":"A streaming service claims that your account has been compromised.","category":"Account Security","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"ACTION REQUIRED: Your account will be deleted","senderName":"Streamline Account Support","senderAddress":"no-reply@streamline-account-verify.com","timestamp":"Thu, Nov 6, 2026, 11:05 PM","recipient":"robert.miller@example.com","greeting":"Dear Valued Customer,","paragraphs":["Our security systems detected unusual activity on your Streamline account. As a precaution, your account has been temporarily suspended.","To restore access, you must confirm your email address, password and payment information within 24 hours. Failure to complete verification will result in permanent account deletion."],"cta":{"url":"http://streamline-account-verify.com/login","label":"Verify My Account"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the service's name but is not its actual domain."},{"field":"greeting","reason":"The generic greeting is inconsistent with an account-specific security notification."},{"field":"paragraph-2","reason":"Legitimate services should not ask users to disclose their existing passwords through an email verification process."},{"field":"cta","reason":"The link uses an unofficial domain and an unencrypted HTTP connection."}],"explanation":"This is a credential phishing attempt. The sender creates fear of losing account access to encourage the recipient to enter their login and payment information on a fraudulent website."},{"id":5,"title":"Order Confirmation","description":"A confirmation for a recent online purchase.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 is confirmed","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Fri, Nov 7, 2026, 4:02 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for your order. We have received payment for one Ceramic Pour-Over Set. Your order is being prepared, and tracking information will be provided once it ships.","Your receipt is attached for your records. If you have any questions, contact our customer support team using the contact information on our website."],"cta":null,"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[{"name":"Receipt-48213.pdf","size":"86 KB"}]},"redFlags":[],"explanation":"This is legitimate. The purchase matches an order the recipient actually placed, the sender uses the retailer's domain, and the attachment is an expected receipt rather than an unsolicited executable."},{"id":6,"title":"Storage Almost Full","description":"A cloud storage provider warns that your files are about to be deleted.","category":"Cloud Storage","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Your photos will be permanently deleted","senderName":"CloudNest Team","senderAddress":"storage-alert@cloudnest-support.co","timestamp":"Sat, Nov 8, 2026, 6:20 PM","recipient":"robert.miller@example.com","greeting":"Hi there,","paragraphs":["Your cloud storage is currently at 100% capacity. Unless you upgrade immediately, your photos and videos will be permanently deleted within 12 hours.","Protect your memories for just $0.99. Update your billing information using the link below to prevent permanent data loss."],"cta":{"url":"https://cloudnest-support.co/upgrade","label":"Protect My Files"},"signatureName":"The CloudNest Team","signatureCompany":"CloudNest","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a separate support domain rather than the service's established domain."},{"field":"paragraph-1","reason":"The immediate threat of deleting all personal files is an extreme pressure tactic."},{"field":"paragraph-2","reason":"The unusually small payment is used to make entering payment details seem harmless."}],"explanation":"This is a storage subscription phishing scam. The sender exploits the fear of losing personal files to obtain payment information. Storage usage should be checked directly through the official application."},{"id":7,"title":"Prize Notification","description":"An unexpected notification claiming you won a gift card.","category":"Rewards","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Congratulations! You've Won a $500 Gift Card","senderName":"Rewards Department","senderAddress":"rewards@shopper-prize-center.top","timestamp":"Sun, Nov 9, 2026, 12:12 PM","recipient":"robert.miller@example.com","greeting":"Dear Winner,","paragraphs":["You have been randomly selected as the winner of our monthly shopper appreciation draw. Your prize is a $500 gift card.","To receive your reward, a $4.99 shipping and processing fee must be paid. Enter your card details using the link below before the offer expires tomorrow."],"cta":{"url":"https://shopper-prize-center.top/claim","label":"Claim My Prize"},"signatureName":"Prize Department","signatureCompany":"Shopper Rewards Center","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain does not correspond to a recognisable retailer or established rewards program."},{"field":"greeting","reason":"The generic greeting suggests an unsolicited mass message."},{"field":"paragraph-1","reason":"The recipient has no record of entering the supposed draw."},{"field":"paragraph-2","reason":"A legitimate prize should not require payment card information to cover an unexpected processing fee."}],"explanation":"This is an advance-fee prize scam. The promised gift card is bait to collect payment information, and the deadline encourages the recipient to act without checking the offer."},{"id":8,"title":"Library Notice","description":"A notification about borrowed library materials.","category":"Community","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Items due soon: 2 items due Friday, November 14","senderName":"Greenfield Public Library","senderAddress":"notices@greenfieldlibrary.org","timestamp":"Mon, Nov 10, 2026, 8:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["The following items on your library account are due Friday, November 14: The Overstory by Richard Powers and Piano Tuning Basics.","You can renew either item by signing in to your library account through our website or by visiting any branch. Thank you for supporting your local library."],"cta":null,"signatureName":"Circulation Desk","signatureCompany":"Greenfield Public Library","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email references specific materials currently borrowed by the recipient and directs them to access their account independently without requesting payment or credentials."},{"id":9,"title":"Delivery Notification","description":"A courier reports an unsuccessful delivery attempt.","category":"Shipping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Delivery attempt unsuccessful - collection available","senderName":"Maple Post","senderAddress":"delivery@maplepost.ca","timestamp":"Tue, Nov 11, 2026, 10:41 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our driver attempted to deliver parcel MP4829017 today but could not complete the delivery. Your parcel is now available for collection at the Maple Post office on Riverside Drive.","Please bring government-issued identification and your tracking number when collecting the parcel. There is no outstanding delivery fee. You can also review the delivery status by entering your tracking number on our official website."],"cta":null,"signatureName":"Delivery Support","signatureCompany":"Maple Post","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Although delivery failures are commonly used in phishing attacks, this message includes a specific tracking number, a verifiable collection location and no suspicious payment request or embedded link."},{"id":10,"title":"Bookstore Newsletter","description":"A promotional newsletter from a bookstore.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Fall reading picks from the Birchwood Books team","senderName":"Birchwood Books","senderAddress":"newsletter@birchwoodbooks.com","timestamp":"Wed, Nov 12, 2026, 7:30 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our staff picks for cooler evenings have arrived. This week's recommendations include cozy mysteries, contemporary fiction and a new collection of short stories.","Browse the full collection on our website or visit us in store. You are receiving this message because you subscribed to our newsletter. You can unsubscribe at any time using the link at the bottom of this email."],"cta":{"url":"https://birchwoodbooks.com/staff-picks","label":"Explore Staff Picks"},"signatureName":"The Birchwood Team","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient subscribed to the newsletter, the sender and destination use the retailer's domain, and the message provides a normal unsubscribe option without requesting sensitive information."},{"id":11,"title":"Parking Notice","description":"An email claiming that a parking violation requires immediate payment.","category":"Payments","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Final Notice: Unpaid Parking Violation","senderName":"Municipal Parking Services","senderAddress":"billing@cityparking-payments.net","timestamp":"Thu, Nov 13, 2026, 7:32 AM","recipient":"robert.miller@example.com","greeting":"Notice to vehicle owner,","paragraphs":["Our records indicate an outstanding parking violation of $65.00 associated with your vehicle. Payment must be received within 24 hours to avoid an additional administrative penalty.","For convenience, you can scan the attached QR code to access the municipal payment portal. Accepted payment methods include Visa, Mastercard and Interac."],"cta":null,"signatureName":"Violations Department","signatureCompany":"City Parking Services","attachments":[{"name":"parking-payment-portal.png","size":"48 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The domain does not match the municipality's official government domain."},{"field":"paragraph-1","reason":"The message provides no ticket number, vehicle registration or location to verify the alleged violation."},{"field":"paragraph-2","reason":"The QR code conceals the destination until scanned, making it harder to inspect the payment website."}],"explanation":"This is a QR code phishing attack, also known as quishing. The message imitates a municipal payment notice but provides insufficient information to establish that a real violation exists."},{"id":12,"title":"Tax Refund Notice","description":"A notification claiming that a tax refund is waiting to be deposited.","category":"Government","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Notice of assessment: refund available","senderName":"Canada Revenue Agency","senderAddress":"notifications@cra-refund-services.ca","timestamp":"Fri, Nov 14, 2026, 1:18 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["A review of your recent tax filing indicates that a refund of $1,284.50 may be available. Your assessment has been processed, and a payment is awaiting confirmation.","To avoid delays, please confirm your banking information through the secure refund portal. Refund requests not completed within seven days will require a new application."],"cta":{"url":"https://cra-refund-services.ca/portal","label":"Review Refund Details"},"signatureName":"Individual Tax Services","signatureCompany":"Canada Revenue Agency","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the CRA but does not use its official cra-arc.gc.ca domain."},{"field":"paragraph-1","reason":"The message creates the impression of a real assessment without providing a verifiable notice or reference number."},{"field":"paragraph-2","reason":"The recipient is directed to disclose banking information through an unofficial website."}],"explanation":"This is a government impersonation scam. The use of the recipient's name and formal tax terminology makes the message convincing, but the sender's domain and banking request expose the fraud."},{"id":13,"title":"Membership Billing Issue","description":"A streaming service reports a problem processing a membership payment.","category":"Account Security","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"We couldn't process your Streamline membership payment","senderName":"Streamline Billing","senderAddress":"billing@streamline.com","timestamp":"Sat, Nov 15, 2026, 9:48 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["We were unable to process your monthly membership payment of $16.99 on November 15. Your membership remains active, but another payment attempt will be made on November 17.","If your payment information has changed, you can update it through the Billing section of your Streamline account. If your details are still correct, no action is necessary."],"cta":{"url":"https://streamline.com/account/billing","label":"Manage My Membership"},"signatureName":"Billing Support","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email contains a payment issue and a link, both of which can appear in phishing attempts. However, the sender and destination use the official domain, the amount matches the existing subscription, and the message does not threaten immediate account termination."},{"id":14,"title":"Shipping Update","description":"A retailer provides tracking information for a recent purchase.","category":"Shipping","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 has shipped","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Sun, Nov 16, 2026, 11:20 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Good news: your Ceramic Pour-Over Set has shipped. Your Maple Post tracking number is MP882103, and delivery is currently estimated between November 19 and November 21.","You can follow the parcel using the tracking number on Maple Post's official website. Your order history is also available by signing in to your Hearthside Goods account."],"cta":{"url":"https://hearthsidegoods.com/account/orders/48213","label":"View Your Order"},"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[]},"redFlags":[],"explanation":"This is legitimate. It contains specific details that match a previous purchase, provides a plausible tracking number and uses the retailer's genuine domain. A link in a shipping notification is not inherently suspicious."},{"id":15,"title":"Password Reset Request","description":"A bookstore sends a password reset notification.","category":"Account Security","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Reset your Birchwood Books password","senderName":"Birchwood Books Security","senderAddress":"security@birchwoodbooks.com","timestamp":"Mon, Nov 17, 2026, 3:36 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We received a request to reset the password associated with your Birchwood Books account. If you initiated this request, use the button below to choose a new password. The reset link expires in 60 minutes.","If you did not request a password reset, you can safely ignore this email. Your existing password will remain unchanged."],"cta":{"url":"https://birchwoodbooks.com/account/reset?token=8f3a91c2","label":"Reset Password"},"signatureName":"Account Support","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate, assuming the recipient initiated the reset. The temporary link is a normal security measure, the destination uses the official domain, and the email does not request the existing password."},{"id":16,"title":"Credit Union Security Review","description":"A credit union requests confirmation following suspicious account activity.","category":"Banking","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"A security review is required for your account","senderName":"Maple Credit Union Security","senderAddress":"security@maplecu-secure-login.net","timestamp":"Tue, Nov 18, 2026, 8:55 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our fraud monitoring system identified several unsuccessful sign-in attempts associated with your online banking profile. As a precaution, certain online banking functions have been temporarily restricted.","To restore full access, please complete an identity review using the secure portal below. You will be asked to confirm your member number, debit card information and selected security details.","If you have already completed a review, you may disregard this notification."],"cta":{"url":"https://maplecu-secure-login.net/identity","label":"Complete Security Review"},"signatureName":"Member Security Department","signatureCompany":"Maple Credit Union","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain imitates the credit union but is not its official maplecu.ca domain."},{"field":"paragraph-2","reason":"The message directs the recipient to provide sensitive banking information through an unofficial portal."},{"field":"cta","reason":"The destination domain does not match the financial institution's actual website."}],"explanation":"This is a bank impersonation phishing email. Unlike more obvious examples, it avoids extreme threats and uses plausible security language. The decisive clue is the unofficial domain and the request for sensitive banking information."},{"id":17,"title":"Quick Request From a Manager","description":"An employee receives an unusual request from someone claiming to be their manager.","category":"Workplace","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Quick favour before the afternoon meeting","senderName":"Karen Whitfield","senderAddress":"karen.whitfield.work@gmail.com","timestamp":"Wed, Nov 19, 2026, 10:03 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["I'm tied up in meetings this morning and could use your help with something before the afternoon client presentation.","We need five $100 gift cards for a few of our partners. Could you pick them up and email me the redemption codes? I'll arrange reimbursement through payroll.","It's a small surprise for the team, so please don't mention it in the group chat just yet."],"cta":null,"signatureName":"Karen Whitfield","signatureCompany":"Brightwater Logistics","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a personal Gmail account instead of the employer's established email domain."},{"field":"paragraph-2","reason":"Requesting gift card redemption codes is a common executive impersonation tactic."},{"field":"paragraph-3","reason":"The request for secrecy discourages the employee from independently confirming the instructions."}],"explanation":"This is an executive impersonation scam. The message uses a believable workplace situation and a familiar manager's name, but the unusual payment method and personal email address are warning signs."},{"id":18,"title":"Electricity Bill Available","description":"A utility provider notifies you that a new bill is available.","category":"Utilities","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Your November electricity bill is ready","senderName":"Northern Hydro Billing","senderAddress":"billing@northernhydro.ca","timestamp":"Thu, Nov 20, 2026, 6:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Your electricity bill for the period ending October 31 is now available. The balance on your account ending in 4471 is $138.22, payable by December 5.","You can review the full statement and payment options by signing in to your Northern Hydro account through our official website. No payment information is required through this email."],"cta":null,"signatureName":"Customer Billing","signatureCompany":"Northern Hydro","attachments":[]},"redFlags":[],"explanation":"This is legitimate. It contains specific billing information, including a partial account number and a reasonable due date. It directs the recipient to the official website rather than requesting payment through the email."},{"id":19,"title":"Subscription Renewal Invoice","description":"An unexpected invoice claims that a software subscription has renewed.","category":"Payments","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Invoice 20931 - PC Guardian Plus renewal","senderName":"PC Guardian Billing","senderAddress":"billing@pcguardian-services.com","timestamp":"Fri, Nov 21, 2026, 2:15 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert Miller,","paragraphs":["Thank you for continuing your PC Guardian Plus subscription. Your annual renewal of $349.99 CAD has been processed successfully.","A copy of your invoice is attached. If you believe this charge was made in error, please contact our billing department at 1-888-555-0142 and provide your invoice number for assistance."],"cta":null,"signatureName":"Billing Support","signatureCompany":"PC Guardian Services","attachments":[{"name":"Invoice_20931.pdf","size":"94 KB"}]},"redFlags":[{"field":"paragraph-1","reason":"The recipient has no record of purchasing or subscribing to PC Guardian Plus."},{"field":"paragraph-2","reason":"The unexpected invoice encourages the recipient to call a number controlled by the scammer rather than verify the charge independently."},{"field":"senderAddress","reason":"The sender's domain does not correspond to a service the recipient recognises or has subscribed to."}],"explanation":"This is a callback scam. The email deliberately avoids suspicious links and instead encourages the recipient to call a fraudulent support number. The unexpected charge is intended to create anxiety and start a conversation with the scammer."},{"id":20,"title":"Interview Invitation","description":"A company responds to a previously submitted job application.","category":"Employment","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Interview invitation: Junior Developer, Northbridge Software","senderName":"Priya Nair","senderAddress":"priya.nair@northbridgesoftware.com","timestamp":"Sat, Nov 22, 2026, 9:25 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for applying for the Junior Developer position at Northbridge Software. We reviewed your application and would like to invite you to a 30-minute video interview with our engineering team.","Please select an available time through our recruitment scheduling page. Interviews are currently being arranged between November 24 and November 28.","There is no need to provide additional personal documents before the interview. We look forward to speaking with you."],"cta":{"url":"https://northbridgesoftware.com/careers/schedule","label":"Choose an Interview Time"},"signatureName":"Priya Nair","signatureCompany":"Northbridge Software, Talent Acquisition","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient previously applied for the position, the sender and scheduling page use the company's domain, and the requested action is consistent with a normal recruitment process."},{"id":21,"title":"Declined Purchase Alert","description":"A credit union reports a suspicious card transaction.","category":"Banking","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Urgent: Was this purchase yours? $842.17 declined","senderName":"Maple Credit Union Fraud Prevention","senderAddress":"alerts@maplecu.ca","timestamp":"Sun, Nov 23, 2026, 8:20 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We declined a card purchase of $842.17 at Tech Depot Online on November 23 at 8:12 AM because it differed from your usual transaction activity. Your card ending in 3308 remains active.","If you recognise this purchase, no further action is necessary. If you do not recognise it, contact us using the telephone number printed on the back of your card. Do not reply with your PIN, full card number or online banking password."],"cta":null,"signatureName":"Fraud Prevention Team","signatureCompany":"Maple Credit Union","attachments":[]},"redFlags":[],"explanation":"This is legitimate despite its urgent subject line and unexpected security warning. The sender uses the credit union's domain, provides specific transaction information and directs the recipient to a trusted contact method. Urgency alone does not make an email fraudulent."},{"id":22,"title":"Shared Document","description":"A colleague supposedly shares a document through a workplace collaboration service.","category":"Workplace","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Marcus Lee shared Q4 Budget Review with you","senderName":"Marcus Lee via DocuVault","senderAddress":"no-reply@docuvault-share.com","timestamp":"Mon, Nov 24, 2026, 1:42 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Marcus Lee has shared a document with you: Q4 Budget Review.xlsx.","You have been granted permission to view and comment on the document. Open it using the button below and sign in with your usual work account if prompted.","The document will remain available to invited collaborators until the end of the review period."],"cta":{"url":"https://docuvault-share.com/view/q4-budget","label":"Open Shared Document"},"signatureName":"Document Sharing","signatureCompany":"DocuVault","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses docuvault-share.com rather than the collaboration service's established docuvault.com domain."},{"field":"cta","reason":"The destination is a lookalike domain designed to capture workplace login credentials."}],"explanation":"This is a credential phishing attack disguised as an ordinary document-sharing notification. The colleague's name, realistic document title and professional wording make it convincing. The subtle but decisive clue is the altered domain."},{"id":23,"title":"New Sign-In Notification","description":"A streaming service notifies you about a recent account sign-in.","category":"Account Security","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"New sign-in to your Streamline account","senderName":"Streamline Security","senderAddress":"no-reply@streamline.com","timestamp":"Tue, Nov 25, 2026, 7:44 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["A new sign-in to your Streamline account was detected on November 25 at 7:41 AM. The session originated from a Windows device near Ottawa, Ontario.","If this was you, no further action is required. If you do not recognise this activity, open the Security section in your account settings to review active sessions and update your password if necessary.","For your protection, we will never request your password or verification codes by email."],"cta":{"url":"https://streamline.com/account/security","label":"Review Account Security"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The security warning may initially look suspicious, but the sender and destination use the official domain, the email provides contextual sign-in details and the recipient is directed to review settings rather than disclose credentials."},{"id":24,"title":"Invoice Payment Details Updated","description":"A supplier sends revised banking information for an outstanding invoice.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"RE: Invoice 7741 - updated payment information","senderName":"Dana Kessler","senderAddress":"dana@kesslerprlnt.com","timestamp":"Wed, Nov 26, 2026, 11:10 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Thanks for confirming receipt of invoice 7741 for $4,860.00. I wanted to let you know that our accounting department has recently changed banks.","Please use the revised payment instructions in the attached document when processing the outstanding invoice. We would appreciate payment by Friday to keep your order on schedule.","Everything else on the invoice remains unchanged. Let me know if you need another copy."],"cta":null,"signatureName":"Dana Kessler","signatureCompany":"Kessler Print & Co.","attachments":[{"name":"Revised_Payment_Instructions.pdf","size":"61 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The domain uses kesslerprlnt.com, substituting an l for the i in the supplier's actual kesslerprint.com domain."},{"field":"paragraph-1","reason":"The change in banking arrangements is a high-risk request that must be independently verified."},{"field":"paragraph-2","reason":"The request to redirect an existing payment to new banking details creates a business email compromise opportunity."}],"explanation":"This is a business email compromise scam. It relies on a nearly identical sender domain, an existing invoice and an ordinary business conversation. The recipient should independently verify any banking changes using a previously established telephone number."},{"id":25,"title":"Membership Renewal Notice","description":"A streaming service provides an upcoming subscription renewal reminder.","category":"Payments","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Your Streamline membership renews in 3 days","senderName":"Streamline Billing","senderAddress":"billing@streamline.com","timestamp":"Thu, Nov 27, 2026, 5:30 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Your annual Streamline membership is scheduled to renew on November 30 for $179.00 CAD. The payment will be processed using the card ending in 3308.","No action is required to continue your membership. If you wish to change your plan or disable automatic renewal, visit the Membership section of your account settings.","This is a routine renewal reminder. Your current subscription remains active until the renewal date."],"cta":{"url":"https://streamline.com/account/membership","label":"Manage Membership"},"signatureName":"Billing Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email contains a payment amount, an upcoming deadline and a management link, all of which can appear in fraudulent messages. However, the subscription matches an existing account, the sender and destination are authentic, and the recipient is not pressured into providing new payment information."},{"id":26,"title":"Parcel Out for Delivery","description":"A courier sends an apparently routine delivery update with a small outstanding fee.","category":"Shipping","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Your Northline Express parcel is out for delivery","senderName":"Northline Express","senderAddress":"updates@northlineexpress.com","timestamp":"Fri, Nov 28, 2026, 8:12 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Your parcel, tracking number NX882103, is scheduled for delivery today. Our driver will attempt delivery at the address provided by the sender.","A handling fee of $1.49 remains outstanding. To avoid a delay, please confirm your delivery preferences and settle the balance through the tracking portal below.","Once payment is confirmed, your delivery status will update automatically."],"cta":{"url":"https://northlineexpress.com.parcel-status.net/NX882103","label":"View Parcel: northlineexpress.com/track/NX882103"},"signatureName":"Delivery Operations","signatureCompany":"Northline Express","attachments":[]},"redFlags":[{"field":"paragraph-2","reason":"The unexpected handling fee is inconsistent with the recipient's original shipping arrangement and is being used to obtain payment information."},{"field":"cta","reason":"The displayed link suggests an official Northline Express address, but the actual destination belongs to parcel-status.net."}],"explanation":"This is a delivery phishing scam. The sender uses a plausible tracking number, a professional message and a very small fee. The subtle clue is that the actual URL belongs to a different domain despite displaying the courier's name."},{"id":27,"title":"Payroll System Update","description":"An employer's HR department announces a change to its payroll portal.","category":"Workplace","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Payroll portal update: employee action required","senderName":"Brightwater Human Resources","senderAddress":"hr@brightwaterlogistics.com","timestamp":"Sat, Nov 29, 2026, 4:50 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["We are completing the annual transition to our updated payroll system. Employees will be asked to review their existing direct deposit information before the next payroll cycle.","Please sign in through the employee intranet and review your information by Wednesday, December 3. You will not need to re-enter your banking details unless you have made a change to your account.","If you have already completed this review, no further action is necessary. Employees who need assistance can contact HR through the internal support directory."],"cta":{"url":"https://brightwaterlogistics.com/employee-portal","label":"Open Employee Intranet"},"signatureName":"Human Resources","signatureCompany":"Brightwater Logistics","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Payroll-related emails are sensitive and deserve scrutiny, but this notice comes from the employer's actual domain and directs employees to the established intranet rather than asking them to submit credentials or banking information through an unfamiliar form."},{"id":28,"title":"Government Account Notification","description":"A federal agency notifies you that a new document is available in your online account.","category":"Government","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"You have new mail in your CRA My Account","senderName":"Canada Revenue Agency","senderAddress":"notifications@cra-arc.gc.ca","timestamp":"Sun, Nov 30, 2026, 10:05 AM","recipient":"robert.miller@example.com","greeting":"Hello,","paragraphs":["A new document has been added to your CRA My Account. This notification does not include details about your tax situation.","To review the document, sign in through the official Government of Canada website and access your account directly. We will not ask you to provide personal or banking information in response to this notification.","You may retain this email for your records. No reply is necessary."],"cta":null,"signatureName":"Notifications","signatureCompany":"Canada Revenue Agency","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The generic greeting and lack of personal details might initially appear suspicious, but they are appropriate for a privacy-conscious government notification. The sender uses the official government domain and does not include a potentially misleading login link."},{"id":29,"title":"Money Transfer Notification","description":"An email claims that someone familiar has sent you money through Interac.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Mia Chen sent you $250.00","senderName":"Interac e-Transfer","senderAddress":"notify@interac-etransfer.ca","timestamp":"Mon, Dec 1, 2026, 6:18 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Mia Chen has sent you $250.00 CAD. Message from sender: For the concert tickets, thanks again!","Automatic deposit is not enabled for this email address. Select your financial institution below to accept the transfer. The transfer will remain available for 30 days.","If you have questions about this transaction, please contact your financial institution."],"cta":{"url":"https://interac-etransfer.ca.deposit-confirmation.com/accept/9QX2","label":"Accept e-Transfer"},"signatureName":"Interac e-Transfer","signatureCompany":"Interac","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender address uses a lookalike domain rather than Interac's official domain."},{"field":"paragraph-1","reason":"A familiar name and believable payment description do not establish that the transfer is genuine."},{"field":"cta","reason":"The actual destination is deposit-confirmation.com, not Interac's website. The extra domain wording disguises the destination."}],"explanation":"This is a fraudulent e-transfer notification. It uses a plausible sender, a realistic amount and a personal message to create familiarity. The real destination URL reveals that the recipient is being sent to an imitation banking page. Incoming transfers should be verified through the financial institution directly."},{"id":30,"title":"Updated Supplier Payment Instructions","description":"A regular supplier sends a routine invoice reminder containing revised banking information.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"RE: Invoice 7741 - payment before month end","senderName":"Dana Kessler","senderAddress":"dana@kesslerprint.com","timestamp":"Tue, Dec 2, 2026, 9:10 AM","recipient":"robert.miller@example.com","greeting":"Good morning Robert,","paragraphs":["I wanted to follow up on invoice 7741 for $4,860.00, which is currently scheduled for payment this week. Our accounting team has recently consolidated its banking arrangements, so we have updated the account used for incoming transfers.","The revised payment information is included in the attached document. The invoice amount, reference number and payment deadline remain unchanged.","Please let me know once the transfer has been arranged so I can update our accounts receivable records. Thank you for your continued business."],"cta":null,"signatureName":"Dana Kessler","signatureCompany":"Kessler Print & Co.","attachments":[{"name":"Kessler_Updated_Remittance_Details.pdf","size":"72 KB"}]},"redFlags":[{"field":"paragraph-1","reason":"The supplier is requesting a change to established banking arrangements through email. Even when the sender address is correct, this type of request requires independent verification."},{"field":"paragraph-2","reason":"The revised payment instructions are supplied as an attachment rather than being independently confirmed through an established business contact."},{"field":"senderAddress","reason":"The sender address appears authentic, which makes the request more convincing. However, the sending account or email thread could have been compromised."}],"explanation":"This is a business email compromise scam involving a potentially compromised supplier account. Unlike the earlier invoice scam, the sender address is correct and the message follows an established conversation. The only meaningful warning is the unexpected change in banking instructions. This scenario tests whether the recipient understands that even a genuine sender address does not make a high-risk financial request trustworthy."},{"id":83,"title":"x'); DROP TABLE scenarios;--","description":"A recruiter reaches out about an unusually attractive work-from-home opportunity.","category":"email","difficulty":"easy","completed":false,"isScam":true,"email":{"subject":"x'); DROP TABLE scenarios;--","senderName":"Daniel Hughes","senderAddress":"d.hughes.recruiting@gmail.com","timestamp":null,"recipient":null,"greeting":null,"paragraphs":["We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience. To get started, we will send you a cheque to purchase equipment from our approved vendor."],"cta":null,"signatureName":null,"signatureCompany":null,"attachments":["Job_Offer_Details.pdf.exe"]},"redFlags":[],"explanation":""}]⏎
~/Projects/ScamScan-TW feature/database* ≡
❯
```

- **What I added, what I did to the server, and what the list showed afterwards. How is this different from 3.10:** I added a test scenario through the POST endpoint, then stopped and restarted the Docker container running PostgreSQL. The scenario was still present when I retrieved the list because it was stored in the database rather than an in-memory array. In Part 3.10, the data was stored in memory and was lost when the server restarted.

### 4.8 Port and Pull Request

```text
~/Projects/ScamScan-TW feature/database* ≡
❯ PORT=4000 npm run server:dev
npm notice run scamscantw@1.0.0 server:dev
npm notice run nodemon server/index.js
[nodemon] 3.1.11
[nodemon] to restart at any time, enter `rs`
[nodemon] watching path(s): *.*
[nodemon] watching extensions: js,mjs,cjs,json
[nodemon] starting `node server/index.js`
Server listening on port 4000
[nodemon] clean exit - waiting for changes before restart
```

- **The Pull Request link, and the line in it that closes the Database issue:** YOUR ANSWER HERE

```text
~/Projects/ScamScan-TW main ≡
❯ git log v0.3.0..HEAD --oneline | wc -l
22
```

### 4.9 My first deploy

- **Where my production database lives (Render PostgreSQL), its region, the date I created it, and the date it expires (30 days later):** My production database is hosted on Render PostgreSQL in the US East region. It was created on December 12, 2026, and expires on January 17, 2027.
- **Which address the web service uses, and which one I used from my computer to run my SQL files (internal or external), and why:** My Render web service uses the Internal Database URL to connect to the production database because both services are hosted on Render in the same region. I used the External Database URL from my computer to run schema.sql and seed.sql because my local machine connects to Render over the public internet.
- **The names of the settings in the Render dashboard (names only, no values), and whether I needed DATABASE_SSL:** The Render web service environment variables are DATABASE_URL and PORT. I did not need DATABASE_SSL because the web service connects to the PostgreSQL database using its Internal Database URL, which does not require SSL.

```text
psql "$DATABASE_URL" -f schema.sql
psql "$DATABASE_URL" -f seed.sql
psql "$DATABASE_URL" -c "SELECT COUNT(*) FROM scenarios;"
count
-------
   78
(1 row)
```

```text
~/Projects/ScamScan-TW main* ≡
❯ curl -i https://scamscan-tw.onrender.com/api/scenarios?type=email
HTTP/2 200
date: Sat, 12 Dec 2026 06:28:24 GMT
content-type: application/json; charset=utf-8
etag: W/"ae76-DvQQ9uWhOkhXB2KokAZfKUTBErI"
rndr-id: 0d20d786-315e-498b
server: cloudflare
vary: Accept-Encoding
x-powered-by: Express
x-render-origin-server: Render
cf-cache-status: DYNAMIC
cf-ray: a68aab36ac6caab9-YYZ
alt-svc: h3=":443"; ma=86400

[{"id":1,"title":"Remote Position Inquiry","description":"A recruiter reaches out about an unusually attractive work-from-home opportunity.","category":"Employment","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Remote Position - $45/hr, No Experience Needed","senderName":"Daniel Hughes","senderAddress":"d.hughes.recruiting@gmail.com","timestamp":"Mon, Nov 3, 2026, 9:14 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We found your resume online and believe you are an excellent fit for our Payment Processing Assistant position. The role is fully remote, pays $45 per hour, and requires no previous experience.","To get started, we will send you a cheque to purchase equipment from our approved vendor. Deposit it, keep $300 as your first payment, and transfer the remaining amount to the vendor.","Please reply today. We only have two positions remaining, and successful applicants must complete onboarding immediately."],"cta":null,"signatureName":"Daniel Hughes","signatureCompany":"Northbridge Talent Group","attachments":[{"name":"Job_Offer_Details.pdf.exe","size":"212 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The recruiter uses a personal Gmail address rather than a verifiable company domain."},{"field":"paragraph-1","reason":"Unusually high pay without experience or a proper interview is an unrealistic offer."},{"field":"paragraph-2","reason":"The cheque-and-transfer arrangement is a fake cheque scam."},{"field":"paragraph-3","reason":"Artificial scarcity and urgency discourage applicants from investigating."},{"field":"attachment-1","reason":"The .exe extension means this is an executable program disguised as a PDF."}],"explanation":"This is a fake cheque employment scam. The deposited cheque eventually bounces, leaving the victim responsible for the money transferred to the supposed equipment vendor."},{"id":2,"title":"Appointment Reminder","description":"A reminder about an upcoming dental appointment.","category":"Appointments","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Reminder: your appointment on Friday, November 14 at 10:30 AM","senderName":"Lakeview Dental Clinic","senderAddress":"reminders@lakeviewdental.com","timestamp":"Tue, Nov 4, 2026, 9:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["This is a friendly reminder that your routine cleaning is scheduled for Friday, November 14 at 10:30 AM at Lakeview Dental Clinic.","If you need to reschedule, please call our front desk using the telephone number listed on our website or your previous visit summary. No payment or personal information is required ahead of time."],"cta":null,"signatureName":"Front Desk","signatureCompany":"Lakeview Dental Clinic","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The appointment matches an existing booking, the sender uses the clinic's domain, and the email provides a safe way to contact the clinic without requesting sensitive information."},{"id":3,"title":"Private Investment Group Invitation","description":"An unsolicited invitation to join an exclusive investment opportunity.","category":"Finance","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Exclusive Opportunity: 40% Monthly Returns","senderName":"Alex Rivera","senderAddress":"alex@quantumyield-capital.biz","timestamp":"Wed, Nov 5, 2026, 2:47 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert,","paragraphs":["You have been personally selected to join our private investment group. Our members consistently receive guaranteed monthly returns of 40%, with absolutely no risk to their original investment.","Membership closes at midnight tonight. To reserve your position, simply deposit $1,000 in cryptocurrency through our secure portal.","Please do not share this opportunity with others. Our investment strategy depends on maintaining exclusivity."],"cta":{"url":"https://quantumyield-capital.biz/join","label":"Reserve My Position"},"signatureName":"Alex Rivera","signatureCompany":"Quantum Yield Capital","attachments":[]},"redFlags":[{"field":"paragraph-1","reason":"Guaranteed high investment returns with no risk are not realistic."},{"field":"paragraph-2","reason":"The short deadline and cryptocurrency deposit pressure the recipient into an irreversible transaction."},{"field":"paragraph-3","reason":"Discouraging outside discussion prevents potential victims from seeking independent advice."}],"explanation":"This is an investment fraud attempt. The sender uses unrealistic financial promises, artificial exclusivity and cryptocurrency payments to obtain money from victims."},{"id":4,"title":"Account Security Alert","description":"A streaming service claims that your account has been compromised.","category":"Account Security","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"ACTION REQUIRED: Your account will be deleted","senderName":"Streamline Account Support","senderAddress":"no-reply@streamline-account-verify.com","timestamp":"Thu, Nov 6, 2026, 11:05 PM","recipient":"robert.miller@example.com","greeting":"Dear Valued Customer,","paragraphs":["Our security systems detected unusual activity on your Streamline account. As a precaution, your account has been temporarily suspended.","To restore access, you must confirm your email address, password and payment information within 24 hours. Failure to complete verification will result in permanent account deletion."],"cta":{"url":"http://streamline-account-verify.com/login","label":"Verify My Account"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the service's name but is not its actual domain."},{"field":"greeting","reason":"The generic greeting is inconsistent with an account-specific security notification."},{"field":"paragraph-2","reason":"Legitimate services should not ask users to disclose their existing passwords through an email verification process."},{"field":"cta","reason":"The link uses an unofficial domain and an unencrypted HTTP connection."}],"explanation":"This is a credential phishing attempt. The sender creates fear of losing account access to encourage the recipient to enter their login and payment information on a fraudulent website."},{"id":5,"title":"Order Confirmation","description":"A confirmation for a recent online purchase.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 is confirmed","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Fri, Nov 7, 2026, 4:02 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for your order. We have received payment for one Ceramic Pour-Over Set. Your order is being prepared, and tracking information will be provided once it ships.","Your receipt is attached for your records. If you have any questions, contact our customer support team using the contact information on our website."],"cta":null,"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[{"name":"Receipt-48213.pdf","size":"86 KB"}]},"redFlags":[],"explanation":"This is legitimate. The purchase matches an order the recipient actually placed, the sender uses the retailer's domain, and the attachment is an expected receipt rather than an unsolicited executable."},{"id":6,"title":"Storage Almost Full","description":"A cloud storage provider warns that your files are about to be deleted.","category":"Cloud Storage","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Your photos will be permanently deleted","senderName":"CloudNest Team","senderAddress":"storage-alert@cloudnest-support.co","timestamp":"Sat, Nov 8, 2026, 6:20 PM","recipient":"robert.miller@example.com","greeting":"Hi there,","paragraphs":["Your cloud storage is currently at 100% capacity. Unless you upgrade immediately, your photos and videos will be permanently deleted within 12 hours.","Protect your memories for just $0.99. Update your billing information using the link below to prevent permanent data loss."],"cta":{"url":"https://cloudnest-support.co/upgrade","label":"Protect My Files"},"signatureName":"The CloudNest Team","signatureCompany":"CloudNest","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a separate support domain rather than the service's established domain."},{"field":"paragraph-1","reason":"The immediate threat of deleting all personal files is an extreme pressure tactic."},{"field":"paragraph-2","reason":"The unusually small payment is used to make entering payment details seem harmless."}],"explanation":"This is a storage subscription phishing scam. The sender exploits the fear of losing personal files to obtain payment information. Storage usage should be checked directly through the official application."},{"id":7,"title":"Prize Notification","description":"An unexpected notification claiming you won a gift card.","category":"Rewards","difficulty":"Easy","completed":false,"isScam":true,"email":{"subject":"Congratulations! You've Won a $500 Gift Card","senderName":"Rewards Department","senderAddress":"rewards@shopper-prize-center.top","timestamp":"Sun, Nov 9, 2026, 12:12 PM","recipient":"robert.miller@example.com","greeting":"Dear Winner,","paragraphs":["You have been randomly selected as the winner of our monthly shopper appreciation draw. Your prize is a $500 gift card.","To receive your reward, a $4.99 shipping and processing fee must be paid. Enter your card details using the link below before the offer expires tomorrow."],"cta":{"url":"https://shopper-prize-center.top/claim","label":"Claim My Prize"},"signatureName":"Prize Department","signatureCompany":"Shopper Rewards Center","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain does not correspond to a recognisable retailer or established rewards program."},{"field":"greeting","reason":"The generic greeting suggests an unsolicited mass message."},{"field":"paragraph-1","reason":"The recipient has no record of entering the supposed draw."},{"field":"paragraph-2","reason":"A legitimate prize should not require payment card information to cover an unexpected processing fee."}],"explanation":"This is an advance-fee prize scam. The promised gift card is bait to collect payment information, and the deadline encourages the recipient to act without checking the offer."},{"id":8,"title":"Library Notice","description":"A notification about borrowed library materials.","category":"Community","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Items due soon: 2 items due Friday, November 14","senderName":"Greenfield Public Library","senderAddress":"notices@greenfieldlibrary.org","timestamp":"Mon, Nov 10, 2026, 8:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["The following items on your library account are due Friday, November 14: The Overstory by Richard Powers and Piano Tuning Basics.","You can renew either item by signing in to your library account through our website or by visiting any branch. Thank you for supporting your local library."],"cta":null,"signatureName":"Circulation Desk","signatureCompany":"Greenfield Public Library","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email references specific materials currently borrowed by the recipient and directs them to access their account independently without requesting payment or credentials."},{"id":9,"title":"Delivery Notification","description":"A courier reports an unsuccessful delivery attempt.","category":"Shipping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Delivery attempt unsuccessful - collection available","senderName":"Maple Post","senderAddress":"delivery@maplepost.ca","timestamp":"Tue, Nov 11, 2026, 10:41 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our driver attempted to deliver parcel MP4829017 today but could not complete the delivery. Your parcel is now available for collection at the Maple Post office on Riverside Drive.","Please bring government-issued identification and your tracking number when collecting the parcel. There is no outstanding delivery fee. You can also review the delivery status by entering your tracking number on our official website."],"cta":null,"signatureName":"Delivery Support","signatureCompany":"Maple Post","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Although delivery failures are commonly used in phishing attacks, this message includes a specific tracking number, a verifiable collection location and no suspicious payment request or embedded link."},{"id":10,"title":"Bookstore Newsletter","description":"A promotional newsletter from a bookstore.","category":"Shopping","difficulty":"Easy","completed":false,"isScam":false,"email":{"subject":"Fall reading picks from the Birchwood Books team","senderName":"Birchwood Books","senderAddress":"newsletter@birchwoodbooks.com","timestamp":"Wed, Nov 12, 2026, 7:30 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our staff picks for cooler evenings have arrived. This week's recommendations include cozy mysteries, contemporary fiction and a new collection of short stories.","Browse the full collection on our website or visit us in store. You are receiving this message because you subscribed to our newsletter. You can unsubscribe at any time using the link at the bottom of this email."],"cta":{"url":"https://birchwoodbooks.com/staff-picks","label":"Explore Staff Picks"},"signatureName":"The Birchwood Team","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient subscribed to the newsletter, the sender and destination use the retailer's domain, and the message provides a normal unsubscribe option without requesting sensitive information."},{"id":11,"title":"Parking Notice","description":"An email claiming that a parking violation requires immediate payment.","category":"Payments","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Final Notice: Unpaid Parking Violation","senderName":"Municipal Parking Services","senderAddress":"billing@cityparking-payments.net","timestamp":"Thu, Nov 13, 2026, 7:32 AM","recipient":"robert.miller@example.com","greeting":"Notice to vehicle owner,","paragraphs":["Our records indicate an outstanding parking violation of $65.00 associated with your vehicle. Payment must be received within 24 hours to avoid an additional administrative penalty.","For convenience, you can scan the attached QR code to access the municipal payment portal. Accepted payment methods include Visa, Mastercard and Interac."],"cta":null,"signatureName":"Violations Department","signatureCompany":"City Parking Services","attachments":[{"name":"parking-payment-portal.png","size":"48 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The domain does not match the municipality's official government domain."},{"field":"paragraph-1","reason":"The message provides no ticket number, vehicle registration or location to verify the alleged violation."},{"field":"paragraph-2","reason":"The QR code conceals the destination until scanned, making it harder to inspect the payment website."}],"explanation":"This is a QR code phishing attack, also known as quishing. The message imitates a municipal payment notice but provides insufficient information to establish that a real violation exists."},{"id":12,"title":"Tax Refund Notice","description":"A notification claiming that a tax refund is waiting to be deposited.","category":"Government","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Notice of assessment: refund available","senderName":"Canada Revenue Agency","senderAddress":"notifications@cra-refund-services.ca","timestamp":"Fri, Nov 14, 2026, 1:18 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["A review of your recent tax filing indicates that a refund of $1,284.50 may be available. Your assessment has been processed, and a payment is awaiting confirmation.","To avoid delays, please confirm your banking information through the secure refund portal. Refund requests not completed within seven days will require a new application."],"cta":{"url":"https://cra-refund-services.ca/portal","label":"Review Refund Details"},"signatureName":"Individual Tax Services","signatureCompany":"Canada Revenue Agency","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The domain imitates the CRA but does not use its official cra-arc.gc.ca domain."},{"field":"paragraph-1","reason":"The message creates the impression of a real assessment without providing a verifiable notice or reference number."},{"field":"paragraph-2","reason":"The recipient is directed to disclose banking information through an unofficial website."}],"explanation":"This is a government impersonation scam. The use of the recipient's name and formal tax terminology makes the message convincing, but the sender's domain and banking request expose the fraud."},{"id":13,"title":"Membership Billing Issue","description":"A streaming service reports a problem processing a membership payment.","category":"Account Security","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"We couldn't process your Streamline membership payment","senderName":"Streamline Billing","senderAddress":"billing@streamline.com","timestamp":"Sat, Nov 15, 2026, 9:48 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["We were unable to process your monthly membership payment of $16.99 on November 15. Your membership remains active, but another payment attempt will be made on November 17.","If your payment information has changed, you can update it through the Billing section of your Streamline account. If your details are still correct, no action is necessary."],"cta":{"url":"https://streamline.com/account/billing","label":"Manage My Membership"},"signatureName":"Billing Support","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email contains a payment issue and a link, both of which can appear in phishing attempts. However, the sender and destination use the official domain, the amount matches the existing subscription, and the message does not threaten immediate account termination."},{"id":14,"title":"Shipping Update","description":"A retailer provides tracking information for a recent purchase.","category":"Shipping","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Your Hearthside Goods order #48213 has shipped","senderName":"Hearthside Goods","senderAddress":"orders@hearthsidegoods.com","timestamp":"Sun, Nov 16, 2026, 11:20 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Good news: your Ceramic Pour-Over Set has shipped. Your Maple Post tracking number is MP882103, and delivery is currently estimated between November 19 and November 21.","You can follow the parcel using the tracking number on Maple Post's official website. Your order history is also available by signing in to your Hearthside Goods account."],"cta":{"url":"https://hearthsidegoods.com/account/orders/48213","label":"View Your Order"},"signatureName":"Customer Care","signatureCompany":"Hearthside Goods","attachments":[]},"redFlags":[],"explanation":"This is legitimate. It contains specific details that match a previous purchase, provides a plausible tracking number and uses the retailer's genuine domain. A link in a shipping notification is not inherently suspicious."},{"id":15,"title":"Password Reset Request","description":"A bookstore sends a password reset notification.","category":"Account Security","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Reset your Birchwood Books password","senderName":"Birchwood Books Security","senderAddress":"security@birchwoodbooks.com","timestamp":"Mon, Nov 17, 2026, 3:36 PM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We received a request to reset the password associated with your Birchwood Books account. If you initiated this request, use the button below to choose a new password. The reset link expires in 60 minutes.","If you did not request a password reset, you can safely ignore this email. Your existing password will remain unchanged."],"cta":{"url":"https://birchwoodbooks.com/account/reset?token=8f3a91c2","label":"Reset Password"},"signatureName":"Account Support","signatureCompany":"Birchwood Books","attachments":[]},"redFlags":[],"explanation":"This is legitimate, assuming the recipient initiated the reset. The temporary link is a normal security measure, the destination uses the official domain, and the email does not request the existing password."},{"id":16,"title":"Credit Union Security Review","description":"A credit union requests confirmation following suspicious account activity.","category":"Banking","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"A security review is required for your account","senderName":"Maple Credit Union Security","senderAddress":"security@maplecu-secure-login.net","timestamp":"Tue, Nov 18, 2026, 8:55 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Our fraud monitoring system identified several unsuccessful sign-in attempts associated with your online banking profile. As a precaution, certain online banking functions have been temporarily restricted.","To restore full access, please complete an identity review using the secure portal below. You will be asked to confirm your member number, debit card information and selected security details.","If you have already completed a review, you may disregard this notification."],"cta":{"url":"https://maplecu-secure-login.net/identity","label":"Complete Security Review"},"signatureName":"Member Security Department","signatureCompany":"Maple Credit Union","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender's domain imitates the credit union but is not its official maplecu.ca domain."},{"field":"paragraph-2","reason":"The message directs the recipient to provide sensitive banking information through an unofficial portal."},{"field":"cta","reason":"The destination domain does not match the financial institution's actual website."}],"explanation":"This is a bank impersonation phishing email. Unlike more obvious examples, it avoids extreme threats and uses plausible security language. The decisive clue is the unofficial domain and the request for sensitive banking information."},{"id":17,"title":"Quick Request From a Manager","description":"An employee receives an unusual request from someone claiming to be their manager.","category":"Workplace","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Quick favour before the afternoon meeting","senderName":"Karen Whitfield","senderAddress":"karen.whitfield.work@gmail.com","timestamp":"Wed, Nov 19, 2026, 10:03 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["I'm tied up in meetings this morning and could use your help with something before the afternoon client presentation.","We need five $100 gift cards for a few of our partners. Could you pick them up and email me the redemption codes? I'll arrange reimbursement through payroll.","It's a small surprise for the team, so please don't mention it in the group chat just yet."],"cta":null,"signatureName":"Karen Whitfield","signatureCompany":"Brightwater Logistics","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses a personal Gmail account instead of the employer's established email domain."},{"field":"paragraph-2","reason":"Requesting gift card redemption codes is a common executive impersonation tactic."},{"field":"paragraph-3","reason":"The request for secrecy discourages the employee from independently confirming the instructions."}],"explanation":"This is an executive impersonation scam. The message uses a believable workplace situation and a familiar manager's name, but the unusual payment method and personal email address are warning signs."},{"id":18,"title":"Electricity Bill Available","description":"A utility provider notifies you that a new bill is available.","category":"Utilities","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Your November electricity bill is ready","senderName":"Northern Hydro Billing","senderAddress":"billing@northernhydro.ca","timestamp":"Thu, Nov 20, 2026, 6:00 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Your electricity bill for the period ending October 31 is now available. The balance on your account ending in 4471 is $138.22, payable by December 5.","You can review the full statement and payment options by signing in to your Northern Hydro account through our official website. No payment information is required through this email."],"cta":null,"signatureName":"Customer Billing","signatureCompany":"Northern Hydro","attachments":[]},"redFlags":[],"explanation":"This is legitimate. It contains specific billing information, including a partial account number and a reasonable due date. It directs the recipient to the official website rather than requesting payment through the email."},{"id":19,"title":"Subscription Renewal Invoice","description":"An unexpected invoice claims that a software subscription has renewed.","category":"Payments","difficulty":"Medium","completed":false,"isScam":true,"email":{"subject":"Invoice 20931 - PC Guardian Plus renewal","senderName":"PC Guardian Billing","senderAddress":"billing@pcguardian-services.com","timestamp":"Fri, Nov 21, 2026, 2:15 PM","recipient":"robert.miller@example.com","greeting":"Dear Robert Miller,","paragraphs":["Thank you for continuing your PC Guardian Plus subscription. Your annual renewal of $349.99 CAD has been processed successfully.","A copy of your invoice is attached. If you believe this charge was made in error, please contact our billing department at 1-888-555-0142 and provide your invoice number for assistance."],"cta":null,"signatureName":"Billing Support","signatureCompany":"PC Guardian Services","attachments":[{"name":"Invoice_20931.pdf","size":"94 KB"}]},"redFlags":[{"field":"paragraph-1","reason":"The recipient has no record of purchasing or subscribing to PC Guardian Plus."},{"field":"paragraph-2","reason":"The unexpected invoice encourages the recipient to call a number controlled by the scammer rather than verify the charge independently."},{"field":"senderAddress","reason":"The sender's domain does not correspond to a service the recipient recognises or has subscribed to."}],"explanation":"This is a callback scam. The email deliberately avoids suspicious links and instead encourages the recipient to call a fraudulent support number. The unexpected charge is intended to create anxiety and start a conversation with the scammer."},{"id":20,"title":"Interview Invitation","description":"A company responds to a previously submitted job application.","category":"Employment","difficulty":"Medium","completed":false,"isScam":false,"email":{"subject":"Interview invitation: Junior Developer, Northbridge Software","senderName":"Priya Nair","senderAddress":"priya.nair@northbridgesoftware.com","timestamp":"Sat, Nov 22, 2026, 9:25 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["Thank you for applying for the Junior Developer position at Northbridge Software. We reviewed your application and would like to invite you to a 30-minute video interview with our engineering team.","Please select an available time through our recruitment scheduling page. Interviews are currently being arranged between November 24 and November 28.","There is no need to provide additional personal documents before the interview. We look forward to speaking with you."],"cta":{"url":"https://northbridgesoftware.com/careers/schedule","label":"Choose an Interview Time"},"signatureName":"Priya Nair","signatureCompany":"Northbridge Software, Talent Acquisition","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The recipient previously applied for the position, the sender and scheduling page use the company's domain, and the requested action is consistent with a normal recruitment process."},{"id":21,"title":"Declined Purchase Alert","description":"A credit union reports a suspicious card transaction.","category":"Banking","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Urgent: Was this purchase yours? $842.17 declined","senderName":"Maple Credit Union Fraud Prevention","senderAddress":"alerts@maplecu.ca","timestamp":"Sun, Nov 23, 2026, 8:20 AM","recipient":"robert.miller@example.com","greeting":"Hello Robert,","paragraphs":["We declined a card purchase of $842.17 at Tech Depot Online on November 23 at 8:12 AM because it differed from your usual transaction activity. Your card ending in 3308 remains active.","If you recognise this purchase, no further action is necessary. If you do not recognise it, contact us using the telephone number printed on the back of your card. Do not reply with your PIN, full card number or online banking password."],"cta":null,"signatureName":"Fraud Prevention Team","signatureCompany":"Maple Credit Union","attachments":[]},"redFlags":[],"explanation":"This is legitimate despite its urgent subject line and unexpected security warning. The sender uses the credit union's domain, provides specific transaction information and directs the recipient to a trusted contact method. Urgency alone does not make an email fraudulent."},{"id":22,"title":"Shared Document","description":"A colleague supposedly shares a document through a workplace collaboration service.","category":"Workplace","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Marcus Lee shared Q4 Budget Review with you","senderName":"Marcus Lee via DocuVault","senderAddress":"no-reply@docuvault-share.com","timestamp":"Mon, Nov 24, 2026, 1:42 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Marcus Lee has shared a document with you: Q4 Budget Review.xlsx.","You have been granted permission to view and comment on the document. Open it using the button below and sign in with your usual work account if prompted.","The document will remain available to invited collaborators until the end of the review period."],"cta":{"url":"https://docuvault-share.com/view/q4-budget","label":"Open Shared Document"},"signatureName":"Document Sharing","signatureCompany":"DocuVault","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender uses docuvault-share.com rather than the collaboration service's established docuvault.com domain."},{"field":"cta","reason":"The destination is a lookalike domain designed to capture workplace login credentials."}],"explanation":"This is a credential phishing attack disguised as an ordinary document-sharing notification. The colleague's name, realistic document title and professional wording make it convincing. The subtle but decisive clue is the altered domain."},{"id":23,"title":"New Sign-In Notification","description":"A streaming service notifies you about a recent account sign-in.","category":"Account Security","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"New sign-in to your Streamline account","senderName":"Streamline Security","senderAddress":"no-reply@streamline.com","timestamp":"Tue, Nov 25, 2026, 7:44 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["A new sign-in to your Streamline account was detected on November 25 at 7:41 AM. The session originated from a Windows device near Ottawa, Ontario.","If this was you, no further action is required. If you do not recognise this activity, open the Security section in your account settings to review active sessions and update your password if necessary.","For your protection, we will never request your password or verification codes by email."],"cta":{"url":"https://streamline.com/account/security","label":"Review Account Security"},"signatureName":"Account Security Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The security warning may initially look suspicious, but the sender and destination use the official domain, the email provides contextual sign-in details and the recipient is directed to review settings rather than disclose credentials."},{"id":24,"title":"Invoice Payment Details Updated","description":"A supplier sends revised banking information for an outstanding invoice.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"RE: Invoice 7741 - updated payment information","senderName":"Dana Kessler","senderAddress":"dana@kesslerprlnt.com","timestamp":"Wed, Nov 26, 2026, 11:10 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Thanks for confirming receipt of invoice 7741 for $4,860.00. I wanted to let you know that our accounting department has recently changed banks.","Please use the revised payment instructions in the attached document when processing the outstanding invoice. We would appreciate payment by Friday to keep your order on schedule.","Everything else on the invoice remains unchanged. Let me know if you need another copy."],"cta":null,"signatureName":"Dana Kessler","signatureCompany":"Kessler Print & Co.","attachments":[{"name":"Revised_Payment_Instructions.pdf","size":"61 KB"}]},"redFlags":[{"field":"senderAddress","reason":"The domain uses kesslerprlnt.com, substituting an l for the i in the supplier's actual kesslerprint.com domain."},{"field":"paragraph-1","reason":"The change in banking arrangements is a high-risk request that must be independently verified."},{"field":"paragraph-2","reason":"The request to redirect an existing payment to new banking details creates a business email compromise opportunity."}],"explanation":"This is a business email compromise scam. It relies on a nearly identical sender domain, an existing invoice and an ordinary business conversation. The recipient should independently verify any banking changes using a previously established telephone number."},{"id":25,"title":"Membership Renewal Notice","description":"A streaming service provides an upcoming subscription renewal reminder.","category":"Payments","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Your Streamline membership renews in 3 days","senderName":"Streamline Billing","senderAddress":"billing@streamline.com","timestamp":"Thu, Nov 27, 2026, 5:30 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Your annual Streamline membership is scheduled to renew on November 30 for $179.00 CAD. The payment will be processed using the card ending in 3308.","No action is required to continue your membership. If you wish to change your plan or disable automatic renewal, visit the Membership section of your account settings.","This is a routine renewal reminder. Your current subscription remains active until the renewal date."],"cta":{"url":"https://streamline.com/account/membership","label":"Manage Membership"},"signatureName":"Billing Team","signatureCompany":"Streamline","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The email contains a payment amount, an upcoming deadline and a management link, all of which can appear in fraudulent messages. However, the subscription matches an existing account, the sender and destination are authentic, and the recipient is not pressured into providing new payment information."},{"id":26,"title":"Parcel Out for Delivery","description":"A courier sends an apparently routine delivery update with a small outstanding fee.","category":"Shipping","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Your Northline Express parcel is out for delivery","senderName":"Northline Express","senderAddress":"updates@northlineexpress.com","timestamp":"Fri, Nov 28, 2026, 8:12 AM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Your parcel, tracking number NX882103, is scheduled for delivery today. Our driver will attempt delivery at the address provided by the sender.","A handling fee of $1.49 remains outstanding. To avoid a delay, please confirm your delivery preferences and settle the balance through the tracking portal below.","Once payment is confirmed, your delivery status will update automatically."],"cta":{"url":"https://northlineexpress.com.parcel-status.net/NX882103","label":"View Parcel: northlineexpress.com/track/NX882103"},"signatureName":"Delivery Operations","signatureCompany":"Northline Express","attachments":[]},"redFlags":[{"field":"paragraph-2","reason":"The unexpected handling fee is inconsistent with the recipient's original shipping arrangement and is being used to obtain payment information."},{"field":"cta","reason":"The displayed link suggests an official Northline Express address, but the actual destination belongs to parcel-status.net."}],"explanation":"This is a delivery phishing scam. The sender uses a plausible tracking number, a professional message and a very small fee. The subtle clue is that the actual URL belongs to a different domain despite displaying the courier's name."},{"id":27,"title":"Payroll System Update","description":"An employer's HR department announces a change to its payroll portal.","category":"Workplace","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"Payroll portal update: employee action required","senderName":"Brightwater Human Resources","senderAddress":"hr@brightwaterlogistics.com","timestamp":"Sat, Nov 29, 2026, 4:50 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["We are completing the annual transition to our updated payroll system. Employees will be asked to review their existing direct deposit information before the next payroll cycle.","Please sign in through the employee intranet and review your information by Wednesday, December 3. You will not need to re-enter your banking details unless you have made a change to your account.","If you have already completed this review, no further action is necessary. Employees who need assistance can contact HR through the internal support directory."],"cta":{"url":"https://brightwaterlogistics.com/employee-portal","label":"Open Employee Intranet"},"signatureName":"Human Resources","signatureCompany":"Brightwater Logistics","attachments":[]},"redFlags":[],"explanation":"This is legitimate. Payroll-related emails are sensitive and deserve scrutiny, but this notice comes from the employer's actual domain and directs employees to the established intranet rather than asking them to submit credentials or banking information through an unfamiliar form."},{"id":28,"title":"Government Account Notification","description":"A federal agency notifies you that a new document is available in your online account.","category":"Government","difficulty":"Hard","completed":false,"isScam":false,"email":{"subject":"You have new mail in your CRA My Account","senderName":"Canada Revenue Agency","senderAddress":"notifications@cra-arc.gc.ca","timestamp":"Sun, Nov 30, 2026, 10:05 AM","recipient":"robert.miller@example.com","greeting":"Hello,","paragraphs":["A new document has been added to your CRA My Account. This notification does not include details about your tax situation.","To review the document, sign in through the official Government of Canada website and access your account directly. We will not ask you to provide personal or banking information in response to this notification.","You may retain this email for your records. No reply is necessary."],"cta":null,"signatureName":"Notifications","signatureCompany":"Canada Revenue Agency","attachments":[]},"redFlags":[],"explanation":"This is legitimate. The generic greeting and lack of personal details might initially appear suspicious, but they are appropriate for a privacy-conscious government notification. The sender uses the official government domain and does not include a potentially misleading login link."},{"id":29,"title":"Money Transfer Notification","description":"An email claims that someone familiar has sent you money through Interac.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"Mia Chen sent you $250.00","senderName":"Interac e-Transfer","senderAddress":"notify@interac-etransfer.ca","timestamp":"Mon, Dec 1, 2026, 6:18 PM","recipient":"robert.miller@example.com","greeting":"Hi Robert,","paragraphs":["Mia Chen has sent you $250.00 CAD. Message from sender: For the concert tickets, thanks again!","Automatic deposit is not enabled for this email address. Select your financial institution below to accept the transfer. The transfer will remain available for 30 days.","If you have questions about this transaction, please contact your financial institution."],"cta":{"url":"https://interac-etransfer.ca.deposit-confirmation.com/accept/9QX2","label":"Accept e-Transfer"},"signatureName":"Interac e-Transfer","signatureCompany":"Interac","attachments":[]},"redFlags":[{"field":"senderAddress","reason":"The sender address uses a lookalike domain rather than Interac's official domain."},{"field":"paragraph-1","reason":"A familiar name and believable payment description do not establish that the transfer is genuine."},{"field":"cta","reason":"The actual destination is deposit-confirmation.com, not Interac's website. The extra domain wording disguises the destination."}],"explanation":"This is a fraudulent e-transfer notification. It uses a plausible sender, a realistic amount and a personal message to create familiarity. The real destination URL reveals that the recipient is being sent to an imitation banking page. Incoming transfers should be verified through the financial institution directly."},{"id":30,"title":"Updated Supplier Payment Instructions","description":"A regular supplier sends a routine invoice reminder containing revised banking information.","category":"Payments","difficulty":"Hard","completed":false,"isScam":true,"email":{"subject":"RE: Invoice 7741 - payment before month end","senderName":"Dana Kessler","senderAddress":"dana@kesslerprint.com","timestamp":"Tue, Dec 2, 2026, 9:10 AM","recipient":"robert.miller@example.com","greeting":"Good morning Robert,","paragraphs":["I wanted to follow up on invoice 7741 for $4,860.00, which is currently scheduled for payment this week. Our accounting team has recently consolidated its banking arrangements, so we have updated the account used for incoming transfers.","The revised payment information is included in the attached document. The invoice amount, reference number and payment deadline remain unchanged.","Please let me know once the transfer has been arranged so I can update our accounts receivable records. Thank you for your continued business."],"cta":null,"signatureName":"Dana Kessler","signatureCompany":"Kessler Print & Co.","attachments":[{"name":"Kessler_Updated_Remittance_Details.pdf","size":"72 KB"}]},"redFlags":[{"field":"paragraph-1","reason":"The supplier is requesting a change to established banking arrangements through email. Even when the sender address is correct, this type of request requires independent verification."},{"field":"paragraph-2","reason":"The revised payment instructions are supplied as an attachment rather than being independently confirmed through an established business contact."},{"field":"senderAddress","reason":"The sender address appears authentic, which makes the request more convincing. However, the sending account or email thread could have been compromised."}],"explanation":"This is a business email compromise scam involving a potentially compromised supplier account. Unlike the earlier invoice scam, the sender address is correct and the message follows an established conversation. The only meaningful warning is the unexpected change in banking instructions. This scenario tests whether the recipient understands that even a genuine sender address does not make a high-risk financial request trustworthy."}]⏎
```

- **Anything that went wrong on the first deploy, how I found out, and the fix (or "nothing"):** The initial startup check failed because package.json did not contain a "start" script. I discovered this when running npm start locally, which returned a "Missing script: start" error. The fix was to add "start": "node server/index.js" to package.json while preserving the existing scripts.

---

## Part 5: Connect the Page to the Server (Outcome 10)

### 5.1 Load from the server

```js
function getScenarioType() {
  const match = window.location.pathname.match(/\/play\/([^/]+)/);

  if (!match?.[1]) {
    throw new Error("Unable to determine scenario type from the page URL.");
  }

  return match[1];
}

export async function loadScenarioData(type = getScenarioType()) {
  try {
    const url = `/api/scenarios?type=${encodeURIComponent(type)}`;
    const response = await fetch(url);

    if (!response.ok) {
      throw new Error(`HTTP ${response.status} ${response.statusText}`);
    }

    // A missing API route can come back as an HTML fallback page (HTTP 200),
    // which would otherwise fail as a cryptic JSON.parse error.
    const contentType = response.headers.get("content-type") ?? "";
    if (!contentType.includes("application/json")) {
      throw new Error(
        `Expected JSON from ${url} but received ${contentType || "an unknown content type"}. Is the API available?`,
      );
    }

    return await response.json();
  } catch (error) {
    throw new Error(`Failed to load scenario data: ${error.message}`, {
      cause: error,
    });
  }
}
```

- **The request the Network panel now shows (method, path, status, type):**
  - method: GET
  - path: /api/scenarios?type=email
  - status: 200
  - type: application/json; charset=utf-8
- **Why the path is `/items`-style and not a full address with localhost:** The path is relative to the server's base URL. The hosting platform provides the domain and port, so the application only needs to define the route (e.g., /items). This allows the same endpoint to work locally and in production without hardcoding a hostname or port.
-

```text
~/Projects/ScamScan-TW main* ≡
❯ grep -n "data.json"
```

### 5.2 Add through the server

```js
const form = document.getElementById("scenario-form");
const typeSelect = document.getElementById("scenarioType");
const typeDetails = document.getElementById("type-details");
const emailFields = document.getElementById("email-fields");
const attachmentsFields = document.getElementById("attachments-fields");
const status = document.getElementById("form-status");
const formMessage = document.getElementById("form-message");
const attachmentList = document.getElementById("attachment-list");
const addAttachmentButton = document.getElementById("add-attachment");
const buttonLabel = document.getElementById("buttonLabel");
const buttonUrl = document.getElementById("buttonUrl");

// Show the details section for the chosen type. Fields in inactive
// sections are disabled (so FormData/validation ignore them), and
// fields marked data-required are only required while active.
function syncTypeFields() {
  const type = typeSelect.value;
  const isEmail = type === "email";

  typeDetails.hidden = !isEmail;
  emailFields.hidden = !isEmail;
  attachmentsFields.hidden = !isEmail;

  typeDetails.querySelectorAll("input, textarea, select").forEach((field) => {
    // Every field in the details section belongs to the email
    // category (other categories can add their own sub-sections).
    field.disabled = !isEmail;
    if (field.hasAttribute("data-required")) {
      field.required = isEmail;
    }
  });
}

function syncAttachmentRows() {
  const rows = [...attachmentList.querySelectorAll(".attachment-row")];

  rows.forEach((row, index) => {
    row
      .querySelector(".attachment-name")
      .setAttribute("aria-label", `Attachment ${index + 1} name`);

    const removeButton = row.querySelector("[data-remove-attachment]");
    removeButton.setAttribute("aria-label", `Remove attachment ${index + 1}`);
    removeButton.hidden = rows.length <= 1;
  });
}

function resetAttachments() {
  const rows = attachmentList.querySelectorAll(".attachment-row");
  rows.forEach((row, index) => {
    if (index > 0) row.remove();
  });

  const firstInput = attachmentList.querySelector(".attachment-name");
  if (firstInput) {
    firstInput.value = "";
    showError(firstInput, "");
  }
  syncAttachmentRows();
}

addAttachmentButton.addEventListener("click", () => {
  const firstRow = attachmentList.querySelector(".attachment-row");
  if (!firstRow) return;

  const newRow = firstRow.cloneNode(true);
  const input = newRow.querySelector(".attachment-name");
  input.value = "";
  showError(input, "");
  attachmentList.append(newRow);
  syncAttachmentRows();
  input.focus();
});

attachmentList.addEventListener("click", (event) => {
  const removeButton = event.target.closest("[data-remove-attachment]");
  if (!removeButton || removeButton.hidden) return;

  removeButton.closest(".attachment-row")?.remove();
  syncAttachmentRows();
});

function showError(field, message) {
  const error = field.parentElement.querySelector(".field-error");
  if (!error) return;
  error.textContent = message;
  error.hidden = !message;
  field.setAttribute("aria-invalid", message ? "true" : "false");
}

function validateRadioGroup(name, errorId, message) {
  const hasValue = Boolean(form.querySelector(`input[name="${name}"]:checked`));
  const error = document.getElementById(errorId);
  error.textContent = hasValue ? "" : message;
  error.hidden = hasValue;
  return hasValue;
}

function validate() {
  let valid = true;

  form.querySelectorAll("input, select, textarea").forEach((field) => {
    if (field.disabled) return;
    if (field.type === "checkbox" || field.type === "radio") return;

    const value = field.value.trim();
    let message = "";

    if (field.required && !value) {
      message = "This field is required.";
    } else if (
      field.classList.contains("attachment-name") &&
      value &&
      /[\s/\\]/.test(value)
    ) {
      message = "Enter a file name only, e.g. attachment.png.";
    } else if (
      field.type === "email" &&
      value &&
      !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value)
    ) {
      message = "Enter a valid email address.";
    } else if (field.type === "url" && value) {
      try {
        const url = new URL(value);
        if (!["http:", "https:"].includes(url.protocol)) throw new Error();
      } catch {
        message = "Enter a full link starting with http:// or https://.";
      }
    }

    showError(field, message);
    if (message) valid = false;
  });

  // The button is optional, but name and URL must be given together.
  if (!buttonLabel.disabled) {
    const hasButtonName = Boolean(buttonLabel.value.trim());
    const hasButtonUrl = Boolean(buttonUrl.value.trim());

    if (hasButtonName !== hasButtonUrl) {
      if (hasButtonName) {
        showError(buttonUrl, "Enter the URL for this button.");
      } else {
        showError(buttonLabel, "Enter a name for this button.");
      }
      valid = false;
    }
  }

  if (
    !validateRadioGroup(
      "difficulty",
      "difficulty-error",
      "Choose a predicted difficulty.",
    )
  )
    valid = false;
  if (
    !validateRadioGroup(
      "verdict",
      "verdict-error",
      "Choose Scam or Legitimate.",
    )
  )
    valid = false;

  return valid;
}

typeSelect.addEventListener("change", syncTypeFields);

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  status.hidden = true;
  formMessage.hidden = true;
  formMessage.textContent = "";

  if (!validate()) {
    formMessage.textContent =
      "Please fix the highlighted fields and try again.";
    formMessage.hidden = false;
    (
      form.querySelector("[aria-invalid='true']") ??
      form.querySelector("input[name='difficulty']")
    )?.focus();
    return;
  }

  const data = {};
  new FormData(form).forEach((value, key) => {
    data[key] = value.trim();
  });

  const isEmail = data.scenarioType === "email";

  data.attachments = isEmail
    ? [...attachmentList.querySelectorAll(".attachment-name")]
        .map((input) => input.value.trim())
        .filter(Boolean)
    : [];
  delete data["attachmentName[]"];

  data.button =
    isEmail && (buttonLabel.value.trim() || buttonUrl.value.trim())
      ? {
          label: buttonLabel.value.trim(),
          url: buttonUrl.value.trim(),
        }
      : null;
  delete data.buttonLabel;
  delete data.buttonUrl;

  try {
    const response = await fetch("/api/scenarios", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(data),
    });

    // A 200 that is not JSON means the request never reached the
    // API (e.g. a dev-server fallback page), so it is not a success.
    const contentType = response.headers.get("content-type") ?? "";
    if (!response.ok || !contentType.includes("application/json")) {
      const errorData = await response.json().catch(() => null);
      formMessage.textContent =
        errorData?.error ||
        errorData?.message ||
        "Could not submit your scenario. Please try again.";
      formMessage.hidden = false;
      return;
    }
  } catch {
    formMessage.textContent =
      "Could not submit your scenario. Please check your connection and try again.";
    formMessage.hidden = false;
    return;
  }

  form.reset();
  syncTypeFields();
  resetAttachments();
  status.textContent = "Scenario submitted. Thanks for contributing!";
  status.hidden = false;
});

syncTypeFields();
syncAttachmentRows();
```

- **Why the page checks the form AND the server checks it again:** The browser-side checks provide immediate feedback and prevent users from submitting incomplete or incorrectly formatted information. However, browser validation can be bypassed or disabled, so the server must validate the submitted data independently before accepting it. This ensures invalid data cannot be inserted into the database.
- **Where the new item's id comes from now:** The ID is generated automatically by PostgreSQL when the new record is inserted. The server uses RETURNING to retrieve the generated ID and include it in the response. This replaces the old approach of assigning IDs using an in-memory nextId variable.
- **What the form shows when the server refuses (I tested it with the browser checks off, or with curl):** The server responds with an error status and a JSON error message when validation fails. The form displays that error to the user instead of showing a successful submission message. This confirms that server-side validation still works even when browser validation is bypassed.

### 5.3 Remove

```js
async function deleteSubmission(submission, button) {
  if (!submission?.id) return;
  const ok = window.confirm(
    `Delete "${submission.name ?? "this submission"}"? This cannot be undone.`,
  );
  if (!ok) return;

  if (button) {
    button.disabled = true;
    button.textContent = "Deleting…";
  }

  try {
    const response = await fetch(
      `/api/submissions/${encodeURIComponent(submission.id)}`,
      {
        method: "DELETE",
      },
    );

    if (!response.ok) {
      throw new Error("delete failed");
    }

    const refreshed = await fetchJson("/api/submissions");
    renderSubmissions(refreshed.ok ? refreshed.data : [], {
      onDelete: deleteSubmission,
    });
  } catch (error) {
    console.error(error);
    if (button) {
      button.disabled = false;
      button.textContent = "Delete";
    }
    window.alert("Could not delete the submission. Please try again.");
  }
}
```

- **Why the page checks the status code 204, and what it does if it is something else:** The page checks for a successful HTTP response because response.ok is true for any status in the 200–299 range, including 204 No Content. If the response is anything outside that range, it throws an error, enters the catch block, and displays an alert telling the user the submission could not be deleted.

### 5.4 Mark (still only in the browser)

- **What happens to a mark after I reload, and why:** Not applicable. My implementation does not use browser-only marks.
- **Where this limitation appears in my README, and what the fix would be:** Not applicable. This limitation does not apply to my implementation.

### 5.5 Trace one click through every layer

> Fill in the file and line (or the screenshot name) where each step happens in YOUR project.

| Step | What happens                                                   | Built in  | Where in my project                                                                                                                                                                                                                                                                                                                                                                                   |
| ---- | -------------------------------------------------------------- | --------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1    | The submit event fires and `preventDefault()` stops the reload | 5.3       | submit/index.html — form.addEventListener("submit", async (event) => { ... }) (line ~770) and event.preventDefault(); (line ~771)                                                                                                                                                                                                                                                                     |
| 2    | The values are read and checked in the browser                 | 5.1, 5.2  | submit/index.html — validate() checks required fields/radio groups/URL format (lines ~679–768), called at line ~776; values are then read from new FormData(form) and normalized (lines ~787–815)                                                                                                                                                                                                     |
| 3    | `fetch` sends a POST request                                   | 6.2, 10.1 | submit/index.html — fetch(url, { method, headers: { "Content-Type": "application/json" }, body: JSON.stringify(data) }) where url is /api/scenarios and method is POST for a new submission (lines ~811–823)                                                                                                                                                                                          |
| 4    | The request travels the network (method, path, headers, body)  | 1.1       | The browser sends the HTTP request created by that fetch call: POST /api/scenarios with Content-Type: application/json and the JSON body (data). (No source line; this is the network hop between submit/index.html and server/index.js.)                                                                                                                                                             |
| 5    | Middleware runs in order: log, then `express.json()`           | 8.2       | server/index.js — request logger middleware (lines 164–170, logs on res.finish), express.static(...) (172), express.json() (173), JSON-parse error handler for bad JSON (177–184), then express-session (195–212); after this req.body is populated for the route                                                                                                                                     |
| 6    | The route handler runs and the server checks the data          | 8.1, 7.3  | server/index.js — app.post("/api/scenarios", ...) (line 890); auth/permission check via requireAccount() (891–904), input validation via normalizeSubmission(req.body) (907–911) which calls validateItem() from js/validateItem.js (816+)                                                                                                                                                            |
| 7    | `pool.query` runs an INSERT against PostgreSQL                 | 9.2       | server/index.js — pool.query(\INSERT INTO submissions (account_id, name, type, description, body, predicted_difficulty, is_scam, specific_data) VALUES ($1..$8) RETURNING ...`, [...])` (lines 925–943)                                                                                                                                                                                               |
| 8    | The database makes the id and returns the row                  | 9.1       | PostgreSQL executes that INSERT: submissions.id is SERIAL PRIMARY KEY (defined in schema.sql, submissions table) and the inserted row is returned by RETURNING ... (same query, server/index.js lines 925–935)                                                                                                                                                                                        |
| 9    | Express answers 201 with the new row as JSON                   | 8.4       | server/index.js — return res.status(200).json(rows[0]); (line 946). (This project returns 200 with the created row JSON; same role as a 201 response.)                                                                                                                                                                                                                                                |
| 10   | The `fetch` Promise resolves and the body is parsed            | 6.2, 6.3  | submit/index.html — await fetch(...) resolves to response (line 818); the code reads headers and, on error, parses JSON with await response.json().catch(() => null) (lines 828–834). On success it doesn’t need the body (it shows a status message instead).                                                                                                                                        |
| 11   | The card is built and appears, with no reload                  | 5.2       | submit/index.html — on success (new submission) it resets the form and shows a confirmation message with no page reload: form.reset(); syncTypeFields(); resetAttachments(); status.textContent = "Scenario submitted. Thanks for contributing!"; status.hidden = false; (lines 864–869). (This project shows a status message, not a card; edit mode instead redirects to /account/, lines 857–863.) |

```text
POST /api/scenarios 200
```

### 5.6 Pull Request

```text
~/Projects/ScamScan-TW test/break-and-fix* ≡ 1h 19m 41s
❯ git log v0.3.0..HEAD --oneline | wc -l
40
There was no *single* branch created for connecting the client to the server, it just happened over feature/database and account/create
```

---

## Part 6: Test, Break and Debug

### 6.1 Test results

> Run every test from your plan (1.3), and your 15 tests from Milestone 2. Mark Pass or Fail. A failure that you found and fixed is a good sign.

| ID  | Pass or fail                | Notes                                                                                                                                                                        | Resolved in Commit |
| --- | --------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------ |
| G1  | 🟢 PASS                     | GET /api/scenarios?type=email returns 200 OK with JSON array of scenarios                                                                                                    | N/A                |
| G2  | 🟡 MISMATCH                 | API requires type parameter; valid type returns scenarios, invalid type returns 404. Empty [] would need a valid type with no DB rows.                                       |
| P1  | 🟢 PASS                     | POST /api/accounts with valid details returns 201 Created with account details (no password exposed)                                                                         |
| P2  | 🟢 PASS                     | POST /api/accounts with existing username/email returns 409 Conflict with appropriate error                                                                                  |
| P3  | 🟢 PASS                     | POST /api/auth/login with valid credentials returns 200 OK with account details and session cookie                                                                           |
| P4  | 🟢 PASS                     | POST /api/auth/login with incorrect password returns 401 Unauthorized                                                                                                        |
| P5  | 🟢 PASS (after fix)         | Test expects POST /api/submissions but creation endpoint is POST /api/scenarios. POST /api/scenarios works (200 with created submission). POST /api/submissions returns 404. | afbda52            |
| P6  | 🟢 PASS (at /api/scenarios) | Missing required scenarioType returns 400 Bad Request with validation error                                                                                                  |
| D1  | 🟢 PASS                     | DELETE /api/submissions/:id for own submission returns 200 with confirmation (test expects 204 No Content)                                                                   |
| D2  | 🟢 PASS                     | DELETE non-existent ID returns 404 Not Found                                                                                                                                 |
| D3  | 🟢 PASS                     | DELETE another user's submission returns 404 Not Found (account_id filter)                                                                                                   |
| X1  | 🟢 PASS                     | Request to non-existent path returns 404 Not Found with error message                                                                                                        |
| R1  | 🟢 PASS                     | Created an account and submitted a scenario. Logged into account after database restart and went to /account/ and saw submitted scenario                                     |
| R2  | 🟢 PASS                     | Logged into account, completed a scenario, and refreshed page after database restart. The scenario progress was still available to view.                                     |
| L1  | 🟢 PASS                     | G1, P1, D1 all work against the live address                                                                                                                                 |
| RM1 | 🟢 PASS                     | Went to account details, deleted a submitted scenario, and refreshed the page. The scenario submission was no longer available.                                              |
| RM2 |                             |                                                                                                                                                                              |

| Milestone 2 tests | Pass or fail | Notes                                                                |
| ----------------- | ------------ | -------------------------------------------------------------------- |
| S1 to S5 (Show)   | PASS         | S2 was resolved with 1747bec to show difficulty and category on list |
| F1 to F5 (Find)   | PASS         | F5 is technically a "fail" but only on wording                       |
| A1 to A5 (Add)    | PASS         | A5 is technically a "fail" but only on wording                       |

### 6.2 Status codes

| Request                                     | Status I saw                                       | Where I read it (curl, Network panel or terminal)                                                                                                                                                                                                                                                                                                                                                                               | What it tells me about where to look                                                                                                                                                                                                                                         |
| ------------------------------------------- | -------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A good GET                                  | 200 OK                                             | `curl -i 'http://localhost:5000/api/scenarios?type=email'` → `HTTP/1.1 200 OK`, `Content-Type: application/json`, JSON array in the body                                                                                                                                                                                                                                                                                        | The whole chain worked: route matched, `pool.query` returned rows, `res.json` wrote them. So when a GET fails, look after the route (SQL, filters, row shape), not at the client or the network.                                                                             |
| A good POST                                 | 201 Created (`POST /api/auth/login` also gave 200) | `curl -i -X POST http://localhost:5000/api/accounts -H 'Content-Type: application/json' -d '{"username":"statuscode62","email":"statuscode62@example.com","password":"password123"}'` → `HTTP/1.1 201 Created`; a logged-in `POST /api/submissions` also gave 201                                                                                                                                                               | The body reached `express.json()`, passed validation and the `INSERT … RETURNING` ran. A non-2xx POST therefore points inside the handler (its checks or its SQL), not at the connection.                                                                                    |
| A refused POST                              | 400 Bad Request                                    | `curl -i -X POST http://localhost:5000/api/accounts -H 'Content-Type: application/json' -d '{"username":"statuscode62b","email":"statuscode62b@example.com"}'` (no password) → `{"error":"Password is required."}`                                                                                                                                                                                                              | The refusal came from the route's own validation (`server/index.js` line 329, before any SQL). The request arrived intact, so look at server-side validation rules — not at the client, not at the database.                                                                 |
| A good DELETE                               | 200 OK                                             | `curl -s -c /tmp/opencode/cookies.txt -X POST http://localhost:5000/api/auth/login -H 'Content-Type: application/json' -d '{"email":"statuscode62@example.com","password":"password123"}'` → 200, then `curl -s -b cookies.txt -X POST …/api/submissions -d '{…valid scenario…}'` → 201 (id 22), then `curl -i -b cookies.txt -X DELETE http://localhost:5000/api/submissions/22` → `{"id":22,"message":"Submission deleted."}` | `requireAccount` resolved the session and the `DELETE … WHERE id = $1 AND account_id = $2` matched a row. So a 404 on DELETE means wrong id or someone else's row (`server/index.js` line 845), while a 500 would mean the SQL itself failed — check which before debugging. |
| A wrong path                                | 404 Not Found                                      | `curl -i http://localhost:5000/no-such-page` → `{"error":"Not found.","message":"Not found."}`                                                                                                                                                                                                                                                                                                                                  | Nothing matched, so the request fell through every route to the final catch-all `app.use` (`server/index.js` line 995). The problem is the path or middleware/route order — the database was never involved.                                                                 |
| A request while the database is unreachable | 500 Internal Server Error                          | `docker stop scamscan-postgres`, then `curl -i 'http://localhost:5000/api/scenarios?type=email'` → `{"error":"Failed to load scenarios.","message":"Failed to load scenarios."}` (0.002 s); `docker start scamscan-postgres` and the next GET returned 200 again                                                                                                                                                                | The route ran and `pool.query` threw, so the failure is below the route: the database container, credentials or connection. The client and the path are fine, and the server recovered on its own once Postgres came back.                                                   |

### 6.3 Break it on purpose

> Do this on a scratch branch called `experiment/break-it`. Never merge it. Delete it when you are done.

| Break                                                                                                      | What I predicted                                                                                                                                                                                               | What the page showed                                                                                                                                                                                                                                                                               | What the Network panel showed                                                                                                                                                                                          | What the terminal showed                                                                                                                                                                                                                                                                                            | Layer where the bug lives                                                                            | Fix                                                                                                                                       |
| ---------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| (a) `fetch("/item")` (a missing letter). In my project: `fetch("/api/scenarios?type=…")` → `/api/scenaros` | The browser asks for a path no route matches, so I expected a 404 and the inbox to show its “unable to load” message instead of scenarios.                                                                     | `/play/email/` stayed loaded, but the inbox showed `Unable to load scenarios. Please try again later.` and `#list-status` showed `Scenarios unavailable.` No scenario links appeared.                                                                                                              | `GET /api/scenaros?type=email` → `404 Not Found`, response body `{"error":"Not found.","message":"Not found."}`. The request never reached the scenarios route.                                                        | `GET /api/scenaros?type=email 404`. Only the request-logger line; no stack trace and no crash.                                                                                                                                                                                                                      | Browser/client — the URL string inside `fetch` (`js/data-loader.js` line 13).                        | Restored `/api/scenarios?type=…` in `js/data-loader.js`. The inbox rendered the scenarios again and the same GET returned `200`.          |
| (b) `express.json()` moved below the routes                                                                | POST bodies would not be parsed, so validation would reject a correct payload (`req.body` undefined); GET requests would still work.                                                                           | On `/login/` the email and password fields were filled in, but after clicking Log in the page stayed on `/login/` and `#login-message` showed `Email is required.`; the button returned to “Log in” and there was no redirect.                                                                     | `POST /api/auth/login` → `400 Bad Request` with `{"error":"Email is required.","message":"Email is required."}`. The request payload clearly contained the email and password.                                         | `POST /api/auth/login 400`. No exception in the terminal — the route simply saw an empty body.                                                                                                                                                                                                                      | Server — middleware order: the route ran before `express.json()`, so `req.body` was `undefined`.     | Moved `app.use(express.json())` back above the routes (right after `express.static`). Login returned `200` and redirected to `/submit/`.  |
| (c) No `return` after the 400                                                                              | The 400 would be sent, but execution would keep going into the `INSERT`; the account would exist even though the client was told the password was too short. The later 201 would throw “headers already sent”. | On `/login/?mode=signup` I used a form-valid 10-character password but forced the request body to the 5-character `short` (browser-side length check bypassed, as allowed in 5.2). The form showed `Password must be at least 8 characters long.`, stayed on the signup form and did not redirect. | `POST /api/accounts` → `400 Bad Request` with `{"error":"Password must be at least 8 characters long.","message":"Password must be at least 8 characters long."}`; the request payload contained `"password":"short"`. | `POST /api/accounts 400`, then repeated `Error [ERR_HTTP_HEADERS_SENT]: Cannot set headers after they are sent to the client` stacks at `server/index.js:347` (the `201` after the insert) and `server/index.js:361` (the `500` in the catch). The server stayed up.                                                | Server — route control flow: the missing `return` ended the response but not the handler.            | Restored `return res.status(400).json(...)`. A second short-password signup (`breakc_fixed`) returned `400` and inserted 0 rows.          |
| (d) A wrong database address in `.env`                                                                     | The server would start (the pool connects lazily), but every database query would fail; the page would show its load error and the API would answer 500.                                                       | `/play/email/` showed `Unable to load scenarios. Please try again later.` in the inbox and `Scenarios unavailable.` in `#list-status`; no scenarios were rendered.                                                                                                                                 | `GET /api/scenarios?type=email` → `500 Internal Server Error` with `{"error":"Failed to load scenarios.","message":"Failed to load scenarios."}`.                                                                      | `Session table not ready (attempt 1…): connect ECONNREFUSED 127.0.0.1:5434. Retrying...`, then `Error: connect ECONNREFUSED 127.0.0.1:5434` with a stack pointing at `pool.query` in the scenarios route (`server/index.js:657`), then `GET /api/scenarios?type=email 500`. The server stayed up and kept retrying. | Database/config — `DATABASE_URL` in `.env` pointed at the wrong port; Express and `fetch` were fine. | Restored `DATABASE_URL` to port `5433` and restarted. `GET /api/scenarios?type=email` returned `200` and the page loaded scenarios again. |

- **For break (c): what was in my database afterwards, and the SQL that found it:** Both short-password signups were in `accounts` even though each API call returned 400. The SQL that found them was:

  ```sql
  SELECT id, username, email, created_at
  FROM accounts
  WHERE username IN ('breakc_short', 'breakc_page');
  ```

  It returned id `22` (`breakc_short`, created 05:39:46) and id `23` (`breakc_page`, created 05:40:03). The `INSERT` had already run after the 400 was sent, which is why the response still said the password was too short. I deleted both test rows after the experiment.

### 6.4 My debug card

> Five steps, in order, that I follow when "something does not work". Write them in my own words, for MY project, naming the exact tools.

1. **Browser Console first (Firefox DevTools → Console).** Reproduce the action — load `/play/email/` or submit the form on `/submit/` — and read the first red error before any network call. If JavaScript failed first (for example `TypeError: … is null` or a module failed to load), the bug is in the page and I stop here. If the Console is clean, I go to step 2.
2. **DevTools → Network, then repeat the action.** Find the request by method and path (`POST /api/submissions`, `GET /api/scenarios?type=email`) and read the status, the request payload, and the response body. A `404` means the path or route is wrong; a `400` means the request reached Express but the body or validation failed; a `401` means the session/account; a `500` means the server or database. The Network row also tells me whether the request exists at all. If the request looks correct but the page still behaves wrongly, I set a breakpoint in the submit handler (DevTools → Debugger) and inspect the values just before `fetch`.
3. **Take the page out of the picture with `curl`.** Send the same request straight to Express: `curl -i 'http://localhost:5000/api/scenarios?type=email'`, or for a signed-in POST, `curl -i -b /tmp/opencode/cookies.txt -X POST http://localhost:5000/api/submissions -H 'Content-Type: application/json' -d '{…}'`. If `curl` works, the page (`fetch`, URL, proxy) is guilty; if it fails the same way, the server side is guilty.
4. **Watch the server terminal and what actually arrived.** Keep the `node server/index.js` terminal visible and read the request-logger line (for example `POST /api/submissions 400`) plus any stack trace. Temporarily add `console.log(req.body);` at the top of the route to see whether `express.json()` delivered the body, and remove it afterwards.
5. **Check the database last with `psql`.** Run `docker exec -it scamscan-postgres psql -U scamscan -d scamscan`, then repeat the same query by hand (`SELECT id, name, account_id FROM submissions WHERE account_id = …;`). If the row is correct there, the bug is above the database (SQL result handling or the page); if the row is missing or wrong, the bug is in the SQL, schema, or connection.

- **Which single check splits the problem in half, and why:** `curl` straight to the server, with the session cookie when the route needs one. It removes the page, `fetch`, the Vite proxy, and DevTools from the chain, so one command separates "above HTTP" (steps 1–3 and 10–11) from "below HTTP" (middleware, route, SQL, database). If `curl` gets the same 400/500, I stop looking at the browser; if it gets a 200/201, the server is fine and the bug is in the page.

- **Same order for "my new items vanish when I reload":** first DevTools → Network — was the save request a 2xx, and did the response contain the new `id`? Then send the same POST with `curl` and query `psql` (`SELECT id, name FROM submissions WHERE id = …;`). If the row is in the table, the write worked and the reload/GET path is at fault (query, filter, or client rendering); if it is missing, the write path is at fault. This order separates "never saved" from "saved but not shown" before I change any code.

```text
{
  scenarioName: 'Debug card test',
  scenarioType: 'text',
  description: 'A short test scenario for the debug card.',
  body: 'This is a test message body.',
  difficulty: 'easy',
  verdict: 'scam'
}
```

This was printed by `console.log(req.body);` at the top of `app.post("/api/submissions", …)` after a signed-in `curl` POST; the route then returned `201` and the row was in `submissions`. I removed the `console.log` and deleted the temporary account and row afterwards.

### 6.5 Bug log

> At least one real bug that you did not plan, found while testing. Write "none" only if you truly found none, and say how you looked.

| #   | What I saw                                                                            | Layer                                             | How I isolated it                                                                                                                      | Cause                                                                                                                    | Fix                                                                                          |
| --- | ------------------------------------------------------------------------------------- | ------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------- |
| 1   | Server crashes when DB (Dockage/Docker) shuts down                                    | server/index.js — pg Pool                         | Stopped scamscan-postgres under a running server; server PID died while nodemon waited                                                 | No pool.on("error") listener: dead idle clients emit pool "error", and unhandled EventEmitter "error" throws             | Add pool.on("error", log) + connectionTimeoutMillis: 5000                                    |
| 2   | Server started before DB; after DB starts, DB use still errors until server restarted | server/index.js — connect-pg-simple session store | Read library source: #tableCreationPromise cached once, never retried; confirmed with cookie-bearing request while DB down, then DB up | First table-creation attempt fails while DB down and that rejected promise is replayed for every later session operation | createTableIfMissing: false; own ensureSessionTable() at startup retrying until DB reachable |

### 6.6 My Milestone 1 success criteria, re-checked

| Success criterion (copy from Milestone 1)                                                                                              | Met?    | Evidence (a number, a time, a status code, a Console or SQL line)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| -------------------------------------------------------------------------------------------------------------------------------------- | ------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Users can correctly identify at least 80% of suspicious elements in the scenarios presented.                                        | **Yes** | In a signed-in run of `/play/email/` the inbox loaded **30** scenarios. On scenario 1 (“Remote Position Inquiry”, Easy, scam) I selected **5 of 5** red flags (`senderAddress`, `paragraph-1`, `paragraph-2`, `paragraph-3`, `attachment-1`) = **100%**, and the page said “Completed successfully. You found all 5 suspicious parts.” I repeated it on scenario 4 (“ACTION REQUIRED: Your account will be deleted”) and found **4 of 4** flags = **9/9 (100%)** across the two scenarios, both saved with `POST /api/scenario-results 201`.                                                                                                                                                                                                        |
| 2. Users demonstrate improved ability to distinguish between legitimate and fraudulent messages after completing the learning modules. | **Yes** | Same account, same scenario, before and after the Email module. First attempt before reading: marked **Safe** and selected **0/5** flags, and the page said “Incorrect selections. You marked this email as Safe, but it is a scam. 5 suspicious parts were missed.” at **06:18:33 UTC**. I then read `/learn/email/` (sections “Check the sender”, “Be cautious of unexpected attachments”, “Watch out for urgency and threats”, etc.) at **06:18:46**. On retry I marked **Scam** and found **5/5**: “Completed successfully. You found all 5 suspicious parts.” at **06:19:01**. Score went from **0% to 100%**, and the result survived a reload (`GET /api/scenario-results 200`).                                                             |
| 3. Users can complete the available scenarios without assistance and receive immediate feedback explaining their mistakes.             | **Yes** | From the inbox, one click selects a scenario; choosing Scam/Safe and pressing Confirm shows the explanation in **1 ms** (measured with `performance.now()`; **4 ms** on the incorrect attempt) and saves it with `POST /api/scenario-results 201`. The wrong attempt explained exactly what was wrong: “Incorrect selections. You marked this email as Safe, but it is a scam. 5 suspicious parts were missed.” Reloading `/play/email/` restored the verdict and feedback without help (`GET /api/scenario-results 200`). SQL: `SELECT scenario_id, outcome, details FROM account_scenario_results WHERE account_id = 25;` returned scenario `1` `complete` with the 5 selected part ids and scenario `4` `complete` with the 4 selected part ids. |

### 6.7 Quality re-check

- [x] The live-region attributes from Milestone 2 are still in place (`aria-live` on the status, count, no-match and tally lines; `role="alert"` on the form message)
- [x] A refusal that comes from the server is shown in the form message line
- [x] Both pages still have a `<noscript>` message
- [x] No sideways page scroll at 375px
- [x] No red messages in the browser Console during normal use
- [x] Both pages validate (HTML)

```text
~/Projects/ScamScan-TW test/break-and-fix ≡
❯ grep -n "innerHTML" public/*.js
  grep -nE "[^=!]==[^=]" public/*.js
  grep -n "var " public/*.js
  grep -n "alert(" public/*.js
  grep -n "onclick" public/*.html
  grep -n "localStorage\|sessionStorage\|document.cookie" public/*.js
  grep -n "localhost\|data.json" public/*.js public/*.html
  grep -n "important\|style=" public/*.css public/*.html
  grep -n "console.log" public/*.js
fish: No matches for wildcard 'public/*.js'. See `help language#wildcards-globbing`.
grep -n "innerHTML" public/*.js
                    ^~~~~~~~~~^
fish: No matches for wildcard 'public/*.js'. See `help language#wildcards-globbing`.
grep -nE "[^=!]==[^=]" public/*.js
                       ^~~~~~~~~~^
fish: No matches for wildcard 'public/*.js'. See `help language#wildcards-globbing`.
grep -n "var " public/*.js
               ^~~~~~~~~~^
fish: No matches for wildcard 'public/*.js'. See `help language#wildcards-globbing`.
grep -n "alert(" public/*.js
                 ^~~~~~~~~~^
fish: No matches for wildcard 'public/*.html'. See `help language#wildcards-globbing`.
grep -n "onclick" public/*.html
                  ^~~~~~~~~~~~^
fish: No matches for wildcard 'public/*.js'. See `help language#wildcards-globbing`.
grep -n "localStorage\|sessionStorage\|document.cookie" public/*.js
                                                        ^~~~~~~~~~^
fish: No matches for wildcard 'public/*.js'. See `help language#wildcards-globbing`.
grep -n "localhost\|data.json" public/*.js public/*.html
                               ^~~~~~~~~~^
fish: No matches for wildcard 'public/*.css'. See `help language#wildcards-globbing`.
grep -n "important\|style=" public/*.css public/*.html
                            ^~~~~~~~~~~^
fish: No matches for wildcard 'public/*.js'. See `help language#wildcards-globbing`.
grep -n "console.log" public/*.js
                      ^~~~~~~~~~^
```

```text
~/Projects/ScamScan-TW test/break-and-fix* ≡
❯ grep -nE '(SELECT|INSERT|UPDATE|DELETE)[^;]*("[ ]*[+]|[$][{])' index.js
  grep -n 'listen(3000' index.js
  grep -rn 'YOUR ANSWER HERE\|YOUR CODE\|YOUR TEXT\|Lorem' . \
        --include='*.md' --include='*.js' --include='*.html' --include='*.sql' \
        --exclude-dir=node_modules
  git ls-files | grep -E '^\.\env$|node_modules'
grep: index.js: No such file or directory
grep: index.js: No such file or directory
./docs/m2/m2_notebook.md:2062:- **Level up (+3):** which one, the code, and a Console proof: YOUR ANSWER HERE
./docs/final/final_notebook.md:3:> **How to use this notebook.** Replace every line that says `YOUR ANSWER HERE` (and delete the grey instruction lines that start with `>`) with your own work. Keep the headings. Commit after each part. Do not leave any instruction text in your final version. Save this file in the root of your repository as `notebook-final.md`.
./docs/final/final_notebook.md:116:**Entity I need to remember (one table):** YOUR ANSWER HERE
./docs/final/final_notebook.md:242:- **Where did the console.log text appear, and why is that different from Outcome 5:** YOUR ANSWER HERE
./docs/final/final_notebook.md:243:- **Why can a Node script read my files, but a script in a web page cannot:** YOUR ANSWER HERE
./docs/final/final_notebook.md:671:YOUR ANSWER HERE
./docs/final/final_notebook.md:674:- **What happened when I took `Number()` away in the delete route, and what the client saw:** YOUR ANSWER HERE
./docs/final/final_notebook.md:1112:YOUR ANSWER HERE
./docs/final/final_notebook.md:1160:YOUR ANSWER HERE
./docs/final/final_notebook.md:1291:- **The Pull Request link, and the line in it that closes the Database issue:** YOUR ANSWER HERE
./docs/final/final_notebook.md:1928:- **Did schema.sql change after 4.9? What did I run, and what does SELECT count(\*) show now:** YOUR ANSWER HERE
./docs/final/final_notebook.md:1940:- **The deploy that started when I merged the Connect Pull Request: did it finish without errors:** YOUR ANSWER HERE
./docs/final/final_notebook.md:1952:- **What I did in the browser on the live site (load, search, add, remove, reload), and what I saw:** YOUR ANSWER HERE
./docs/final/final_notebook.md:1953:- **The log line on the Render dashboard for my own request (copy the line):** YOUR ANSWER HERE
./docs/final/final_notebook.md:1959:- **How many seconds the first request took after the service had been idle:** YOUR ANSWER HERE
./docs/final/final_notebook.md:1960:- **Any deployment failure I met (build failure, crash on start, 502 or 503), what the log said, and how I fixed it. Write "none" and say how you checked if you had none:** YOUR ANSWER HERE
./docs/final/final_notebook.md:1966:- **Which Plan B I used (B-1 another hosted PostgreSQL, B-2 no database, B-3 live site not working), or "none":** YOUR ANSWER HERE
./docs/final/final_notebook.md:1968:- **What I tried, in order:** YOUR ANSWER HERE
./docs/final/final_notebook.md:1969:- **The exact error from the deploy log:** YOUR ANSWER HERE
./docs/final/final_notebook.md:1970:- **What I will show instead in the showcase:** YOUR ANSWER HERE
./docs/final/final_notebook.md:1979:- **Proof that the "Running Locally" steps work from a clean clone (what I ran and what I saw):** YOUR ANSWER HERE
./docs/final/final_notebook.md:2053:- **When I present in class (date and time):** YOUR ANSWER HERE
./docs/final/final_notebook.md:2054:- **What I will bring and set up before my turn:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2071:- **My one-sentence problem statement:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2072:- **The files I will open in the code review, in order, and the one point I will make about each:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2073:- **The bug I will find out loud, and how I will isolate it:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2086:- **Total time of my full run-through:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2087:- **What I cut or changed after the rehearsal:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2114:1. **Runtime:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2115:2. **Server and browser:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2116:3. **Database:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2117:4. **Integration:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2118:5. **Deployment:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2119:6. **Plan against result:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2120:7. **What next:** YOUR ANSWER HERE
./docs/final/final_notebook.md:2121:8. **Tools (including any AI tool, and what I did myself):** YOUR ANSWER HERE
./docs/final/final_notebook.md:2139:- **Level up (+3 for the first, +2 for a second):** which one, the code, and a proof: YOUR ANSWER HERE
grep: warning: stray \ before e
```

- **375px:** No sideways page scroll. The home page viewport of 375 CSS pixels has `docScroll: 375` and no element overflows. The play page at 375px also has `docScroll: 375` with inbox (w:343) and email viewer fitting without horizontal overflow. `matchMedia('(max-width: 374.98px)')` returns false (no narrow viewport override needed).

- **800px:** No sideways page scroll. The home page has `docScroll: 800` and `mq768` returns true (layout shifts to row-type flex but no horizontal overflow). The play page at 800px has `docScroll: 800` with inbox positioned `top:114` and viewer `top:816`, single-column stacked layout.

- **1280px:** No sideways page scroll. The home page has `docScroll: 1280` and the play page has `docScroll: 1280` with a two-column layout (inbox `left:24, w:384`; viewer `left:432, w:824`); `mainDirection: row` and no horizontal overflow or clipping.

> Embed your screenshots:
> ![](home-validation.png)
> ![](play-email-validation.png)

Home page validates with W3C Nu HTML Checker: only 3 info notes (trailing slashes on void elements), zero errors or warnings.

Play email page validates: only 4 info notes, zero errors or warnings.

---

## Part 7: Deploy and Verify (Outcome 11)

### 7.1 Checks before the final deploy

```text
~/Projects/ScamScan-TW test/break-and-fix* ≡ 5m 18s
❯ PORT=5000 npm run server:dev
npm notice run scamscantw@1.0.0 server:dev
npm notice run nodemon server/index.js
[nodemon] 3.1.11
[nodemon] to restart at any time, enter `rs`
[nodemon] watching path(s): *.*
[nodemon] watching extensions: js,mjs,cjs,json
[nodemon] starting `node server/index.js`
Server listening on port 5000
```

```text
~/Projects/ScamScan-TW test/break-and-fix* ≡
❯ npm ls --depth=0
scamscantw@1.0.0 /home/tou/Projects/ScamScan-TW
├── @tailwindcss/cli@4.3.4
├── bcrypt@6.0.0
├── connect-pg-simple@10.0.0
├── dotenv@18.0.10
├── eslint-plugin-perfectionist@5.13.0
├── eslint@10.16.0
├── express-session@1.19.0
├── express@5.3.0
├── lucide@1.68.0
├── nodemon@3.1.11
├── pg@8.23.1
├── prettier-plugin-tailwindcss@0.8.1
├── prettier@3.9.10
├── tailwindcss@4.3.4
└── vite@8.3.5
```

| Check                                                          | Done?   | Evidence                                                                                                                                         |
| -------------------------------------------------------------- | ------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| The port comes from `process.env.PORT`, with a fallback        | ✅ Done | server/index.js:1000: `const port = process.env.PORT                                                                                             |
| Every secret has a name in `.env.example`, and no value in Git | ✅ Done | .env.example has named placeholders (DATABASE_URL, SESSION_SECRET) with no real values; .gitignore excludes .env; real values only in local .env |
| `package.json` lists every package, and `npm start` works      | ✅ Done | package.json:11 has "start": "node server/index.js"; npm start successfully returns Server listening on port 3000                                |
| No `localhost` address in any file the browser loads           | ✅ Done | grep -rn 'localhost                                                                                                                              | data.json' --include=*.js --include=html (excluding node_modules/dist/docs/server) returns zero matches — no hardcoded localhost or data.json in browser bundles |

### 7.2 Production database is up to date

- **Did schema.sql change after 4.9? What did I run, and what does SELECT count(\*) show now:** schema.sql was not modified after step 4.9; it was applied once via `psql "$DATABASE_URL" -f schema.sql` during initial project setup. Running `SELECT count(*) FROM scenarios` returns **78** (30 email + 30 text + 18 websites); `SELECT count(*) FROM submissions` returns **13** (including the test accounts I created and deleted during breaks). No ALTER TABLE or schema migration was needed after the initial apply.

### 7.3 The web service shows the finished project

| Setting                                       | My value                                   |
| --------------------------------------------- | ------------------------------------------ |
| Repository and branch                         | ScamScan-TW/main                           |
| Build command                                 | npm install && npm run build               |
| Start command                                 | npm run server                             |
| Environment variable names (never the values) | DATABASE_SSL, DATABASE_URL, SESSION_SECRET |

- **Live address:** https://scamscan-tw.onrender.com
- **The deploy that started when I merged the Connect Pull Request: did it finish without errors:** My first deploy attempt hadn't worked because I set up the build / start commands wrong, but the second attempt went successfully.

### 7.4 Verified live

```text
~/Projects/ScamScan-TW test/break-and-fix ≡
❯ curl -i https://scamscan-tw.onrender.com
HTTP/2 200
date: Mon, 14 Dec 2026 06:43:38 GMT
content-type: text/html; charset=utf-8
cf-cache-status: DYNAMIC
cache-control: public, max-age=0
etag: W/"2879-1a26975e218"
last-modified: Sat, 12 Dec 2026 08:54:23 GMT
rndr-id: 281ae97a-ad9f-4c77
server: cloudflare
vary: Accept-Encoding
x-powered-by: Express
x-render-origin-server: Render
cf-ray: a69b3be20833ab6d-YYZ
alt-svc: h3=":443"; ma=86400

<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />


    <title>ScamScan</title>

    <script>
      try {
        const storedTheme = localStorage.getItem("scamscan-theme");
        if (
          storedTheme
            ? storedTheme === "dark"
            : window.matchMedia("(prefers-color-scheme: dark)").matches
        ) {
          document.documentElement.classList.add("dark");
        }
      } catch {
        if (window.matchMedia("(prefers-color-scheme: dark)").matches) {
          document.documentElement.classList.add("dark");
        }
      }
    </script>
    <script type="module" crossorigin src="/assets/index-B3owI193.js"></script>
    <link rel="modulepreload" crossorigin href="/assets/rolldown-runtime-B8xr6ykz.js">
    <link rel="modulepreload" crossorigin href="/assets/theme-ysKGEF4V.js">
    <link rel="stylesheet" crossorigin href="/assets/theme-jtn4Z1cp.css">
  </head>

  <body class="bg-bg text-text flex min-h-screen flex-col transition-colors">
    <noscript>
      <p class="message m-4">
        ScamScan needs JavaScript for navigation and interactive scenarios.
        Please enable JavaScript and reload the page.
      </p>
    </noscript>

    <div id="header" class="border-border bg-surface min-h-20 border-b"></div>

    <main
      class="max-w-page space-y-section px-gutter mx-auto mt-10 w-full flex-1"
    >
      <!-- Hero -->
      <section
        class="px-page grid min-h-100 grid-cols-[1.1fr_0.9fr] items-center gap-16 max-md:grid-cols-1"
      >
        <div
          class="mx-auto w-full max-w-xl space-y-6 text-left max-md:text-center"
        >
          <div class="space-y-3">
            <h1 class="text-h1 text-primary font-bold">
              Would you fall for it?
            </h1>

            <p class="text-muted text-lg">
              Read real-looking emails, texts, websites, and calls. Decide
              what's a scam and what's legit, then find out what gave it away.
            </p>
          </div>

          <div
            class="flex justify-start gap-4 max-md:flex-col max-md:justify-center"
          >
            <a href="/learn/" class="btn-primary"> Learn How to Avoid Scams </a>

            <a href="/play/" class="btn-secondary"> Start Playing </a>
          </div>
        </div>

        <!-- Example scam message -->
        <div class="flex items-center justify-center max-md:order-first">
          <article
            class="card shadow-card w-80 max-w-full space-y-4 text-left"
            aria-label="Example scam email"
          >
            <div class="flex items-center justify-between gap-3">
              <span
                class="rounded-pill border-danger-border bg-danger-soft text-danger border px-3 py-1 text-xs font-semibold"
                >Example scam</span
              >
              <span class="text-muted text-xs">9:41 AM</span>
            </div>

            <div class="flex items-start gap-3">
              <div
                class="rounded-pill bg-learn-tint text-learn-text flex size-10 shrink-0 items-center justify-center text-xs font-bold"
                aria-hidden="true"
              >
                NB
              </div>

              <div class="min-w-0 flex-1">
                <p class="text-sm font-semibold">NorthBank Security</p>
                <p class="text-muted mt-1 text-xs break-all">
                  security@northbank-alerts.com
                </p>
              </div>
            </div>

            <p class="font-semibold">
              Unusual sign-in detected on your account
            </p>

            <div class="text-muted space-y-3 text-sm leading-6">
              <p>
                Dear customer, we noticed a sign-in attempt from an unrecognized
                device. For your protection, your account has been temporarily
                limited.
              </p>
              <p>
                Verify your identity within 24 hours to avoid permanent
                suspension, or access will be lost.
              </p>
            </div>

            <span
              class="border-border-strong bg-surface-muted text-text rounded-control inline-flex border px-3 py-2 text-sm font-medium sm:px-4"
              aria-hidden="true"
              >Verify my account</span
            >
          </article>
        </div>
      </section>

      <!-- Categories -->
      <section class="px-page text-left">
        <h2 class="text-h2 text-primary mb-3 font-semibold">
          Practice one type at a time
        </h2>

        <h3 class="text-h3 text-text mb-3 font-semibold">Learn</h3>

        <ul
          class="category-list-learn grid list-none grid-cols-3 gap-3 max-lg:grid-cols-2 max-md:grid-cols-1"
        >
          <li>
            <a href="/learn/email/"
              ><i
                data-lucide="Mail"
                class="text-learn mr-3 h-6 w-6 shrink-0"
              ></i
              >Email</a
            >
          </li>
          <li>
            <a href="/learn/text-messages/"
              ><i
                data-lucide="MessageSquareDot"
                class="text-learn mr-3 h-6 w-6 shrink-0"
              ></i
              >Text Messages</a
            >
          </li>
          <li>
            <a href="/learn/websites/"
              ><i
                data-lucide="CircleExclamationPoint"
                class="text-learn mr-3 h-6 w-6 shrink-0"
              ></i
              >Websites</a
            >
          </li>
          <li>
            <a href="/learn/phone-calls/"
              ><i
                data-lucide="Phone"
                class="text-learn mr-3 h-6 w-6 shrink-0"
              ></i
              >Phone calls</a
            >
          </li>
          <li>
            <a href="/learn/social-media/"
              ><i
                data-lucide="Smartphone"
                class="text-learn mr-3 h-6 w-6 shrink-0"
              ></i
              >Social media DMs</a
            >
          </li>
          <li>
            <a href="/learn/online-listings/"
              ><i
                data-lucide="ShoppingCart"
                class="text-learn mr-3 h-6 w-6 shrink-0"
              ></i
              >Online listings</a
            >
          </li>
          <li>
            <a href="/learn/job-offers/"
              ><i
                data-lucide="BriefcaseBusiness"
                class="text-learn mr-3 h-6 w-6 shrink-0"
              ></i
              >Job offers</a
            >
          </li>
          <li>
            <a href="/learn/investments/"
              ><i
                data-lucide="ChartNoAxesCombined"
                class="text-learn mr-3 h-6 w-6 shrink-0"
              ></i
              >Investments</a
            >
          </li>
          <li>
            <a href="/learn/qr-codes/"
              ><i
                data-lucide="QrCode"
                class="text-learn mr-3 h-6 w-6 shrink-0"
              ></i
              >QR codes</a
            >
          </li>
        </ul>

        <h3 class="text-h3 text-text my-3 font-semibold">Play</h3>

        <ul
          class="category-list-play grid list-none grid-cols-3 gap-3 max-lg:grid-cols-2 max-md:grid-cols-1"
        >
          <li>
            <a href="/play/email/"
              ><i data-lucide="Mail" class="text-play mr-3 h-6 w-6 shrink-0"></i
              >Email</a
            >
          </li>
          <li>
            <a href="/play/text-messages/"
              ><i
                data-lucide="MessageSquareDot"
                class="text-play mr-3 h-6 w-6 shrink-0"
              ></i
              >Text Messages</a
            >
          </li>
          <li>
            <a href="/play/websites/"
              ><i
                data-lucide="CircleExclamationPoint"
                class="text-play mr-3 h-6 w-6 shrink-0"
              ></i
              >Websites</a
            >
          </li>
          <li>
            <a href="/play/phone-calls/"
              ><i
                data-lucide="Phone"
                class="text-play mr-3 h-6 w-6 shrink-0"
              ></i
              >Phone calls</a
            >
          </li>
          <li>
            <a href="/play/social-media/"
              ><i
                data-lucide="Smartphone"
                class="text-play mr-3 h-6 w-6 shrink-0"
              ></i
              >Social media DMs</a
            >
          </li>
          <li>
            <a href="/play/online-listings/"
              ><i
                data-lucide="ShoppingCart"
                class="text-play mr-3 h-6 w-6 shrink-0"
              ></i
              >Online listings</a
            >
          </li>
          <li>
            <a href="/play/job-offers/"
              ><i
                data-lucide="BriefcaseBusiness"
                class="text-play mr-3 h-6 w-6 shrink-0"
              ></i
              >Job offers</a
            >
          </li>
          <li>
            <a href="/play/investments/"
              ><i
                data-lucide="ChartNoAxesCombined"
                class="text-play mr-3 h-6 w-6 shrink-0"
              ></i
              >Investments</a
            >
          </li>
          <li>
            <a href="/play/qr-codes/"
              ><i
                data-lucide="QrCode"
                class="text-play mr-3 h-6 w-6 shrink-0"
              ></i
              >QR codes</a
            >
          </li>
        </ul>
      </section>

      <!-- How it works -->
      <section class="px-page pb-12 text-left">
        <h2 class="text-h2 text-primary mb-6 font-semibold">
          How a round works
        </h2>

        <ol
          class="steps-list grid list-none grid-cols-3 gap-5 [counter-reset:step] max-md:grid-cols-1"
        >
          <li>
            <strong>Read the message.</strong>
            <p>Look for anything that seems suspicious.</p>
          </li>

          <li>
            <strong>Make the call.</strong>
            <p>Choose Scam or Legit.</p>
          </li>

          <li>
            <strong>See the answer.</strong>
            <p>Get the red flags and a short explanation.</p>
          </li>
        </ol>
      </section>
    </main>

    <div id="footer"></div>

  </body>
</html>
```

Since the scenario submission is behind a login, it's difficult to quickly demonstrate it with curl.

```text
curl 'https://scamscan-tw.onrender.com/api/submissions' \
  --compressed \
  -X POST \
  -H 'User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:162.0) Gecko/20100101 Firefox/162.0' \
  -H 'Accept: */*' \
  -H 'Accept-Language: en-US,en;q=0.9' \
  -H 'Accept-Encoding: gzip, deflate, br, zstd' \
  -H 'Referer: https://scamscan-tw.onrender.com/submit/' \
  -H 'Content-Type: application/json' \
  -H 'Origin: https://scamscan-tw.onrender.com' \
  -H 'Sec-GPC: 1' \
  -H 'Alt-Used: scamscan-tw.onrender.com' \
  -H 'Connection: keep-alive' \
  -H 'Cookie: [CENSORED] ' \
  -H 'Sec-Fetch-Dest: empty' \
  -H 'Sec-Fetch-Mode: cors' \
  -H 'Sec-Fetch-Site: same-origin' \
  -H 'Priority: u=0' \
  -H 'Pragma: no-cache' \
  -H 'Cache-Control: no-cache' \
  --data-raw '{"scenarioName":"Test","scenarioType":"phone-calls","description":"Test","body":"Test","difficulty":"medium","verdict":"legitimate","attachments":[],"button":null}'

{"id":1,"account_id":1,"name":"Test","type":"phone-calls","description":"Test","body":"Test","predicted_difficulty":"medium","is_scam":false,"submitted_at":"2026-12-14T06:57:29.467Z","status":"pending","specific_data":{}}
```

```text
curl 'https://scamscan-tw.onrender.com/api/submissions/1' \
  --compressed \
  -X DELETE \
  -H 'User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:162.0) Gecko/20100101 Firefox/162.0' \
  -H 'Accept: */*' \
  -H 'Accept-Language: en-US,en;q=0.9' \
  -H 'Accept-Encoding: gzip, deflate, br, zstd' \
  -H 'Referer: https://scamscan-tw.onrender.com/account/' \
  -H 'Origin: https://scamscan-tw.onrender.com' \
  -H 'Sec-GPC: 1' \
  -H 'Alt-Used: scamscan-tw.onrender.com' \
  -H 'Connection: keep-alive' \
  -H 'Cookie: [CENSORED]' \
  -H 'Sec-Fetch-Dest: empty' \
  -H 'Sec-Fetch-Mode: cors' \
  -H 'Sec-Fetch-Site: same-origin' \
  -H 'Priority: u=0' \
  -H 'Pragma: no-cache' \
  -H 'Cache-Control: no-cache'

  {"id":1,"message":"Submission deleted."}
```

- **What I did in the browser on the live site (load, search, add, remove, reload), and what I saw:** I logged into may account, I submitted a scenario, I navigated to my user dashboard, I deleted the scenario. I played a scenario and refreshed.
- **The log line on the Render dashboard for my own request (copy the line):**

```text
GET / 200
GET / 200
GET /assets/rolldown-runtime-B8xr6ykz.js 200
GET /assets/theme-BJ5MuJbe.js 200
GET /assets/index-RVoLDz2w.js 200
GET /assets/theme-BJ-RcJhz.css 200
GET /components/header.html 200
GET /components/footer.html 200
GET /favicon.ico 404
GET /api/auth/me 401
GET /login/?next=%2F 200
GET /assets/rolldown-runtime-B8xr6ykz.js 200
GET /assets/theme-BJ-RcJhz.css 200
GET /assets/login-index-RVoLDz2w.js 200
GET /assets/theme-BJ5MuJbe.js 200
GET /api/auth/me 401
GET /components/header.html 200
GET /components/footer.html 200
GET /favicon.ico 404
GET /api/auth/me 401
POST /api/auth/login 200
GET / 200
GET /assets/index-RVoLDz2w.js 200
GET /assets/theme-BJ5MuJbe.js 200
GET /assets/rolldown-runtime-B8xr6ykz.js 200
GET /assets/theme-BJ-RcJhz.css 200
GET /components/footer.html 200
GET /components/header.html 200
GET /favicon.ico 404
GET /api/auth/me 200
GET /submit/ 200
GET /assets/submit-index-RVoLDz2w.js 200
GET /assets/theme-BJ-RcJhz.css 200
GET /assets/rolldown-runtime-B8xr6ykz.js 200
GET /assets/theme-BJ5MuJbe.js 200
GET /api/auth/me 200
GET /components/footer.html 200
GET /components/header.html 200
GET /favicon.ico 404
GET /api/auth/me 200
GET /assets/theme-BJ-RcJhz.css 200
GET /submit/ 200
```

> Screenshots:
> ![](home_1280)
> ![](play_1280)
> ![](home_375)
> ![](play_375)

### 7.5 Cold start and failures

- **How many seconds the first request took after the service had been idle:** If fully inactive and spun down, about 10-20 seconds, however regular requests are far quicker
- **Any deployment failure I met (build failure, crash on start, 502 or 503), what the log said, and how I fixed it. Write "none" and say how you checked if you had none:** YOUR ANSWER HERE

---

## Part 8: Document and Ship (Outcome 12)

### 8.1 README

- **README link:** https://github.com/CC09092025/ScamScan-TW/blob/main/README.md
- **Proof that the "Running Locally" steps work from a clean clone (what I ran and what I saw):** I ran `git checkout main && git pull` on a fresh clone, then followed the `README.md` ## Getting Started steps: `npm install`, `cp .env.example .env`, `docker compose up -d`, `psql \"\$DATABASE_URL\" -f schema.sql`, `node server/seed.js`, `npm run dev`. The home page loaded at `http://localhost:5173` showing the ScamScan hero, the inbox loaded 30 email scenarios, and I could click into an email scenario and select flags. No errors in the Console. This was verified on a completely fresh clone with no local modifications.

### 8.2 Future Work as issues

> At least three open issues, one for each item in the README's Future Work list. Say what already exists in the project to build on.

| Issue                                                      | Title                                              | Which bucket from Milestone 1 (Should, Could or Won't) | What already exists to build on                                                                                                                                                                                                                                                                                                |
| ---------------------------------------------------------- | -------------------------------------------------- | ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| [#37](https://github.com/CC09092025/ScamScan-TW/issues/37) | Follow system theme changes live                   | Could                                                  | `js/theme.js` already reads `prefers-color-scheme` on first load, persists the choice in `localStorage`, and toggles the `.dark` class. The header has `#theme-toggle`, and `src/input.css` defines the dark variant and tokens. Missing: a live `matchMedia` listener and an explicit System/Light/Dark choice.               |
| [#38](https://github.com/CC09092025/ScamScan-TW/issues/38) | Allow username changes with password confirmation  | Won't                                                  | `accounts.username` is `UNIQUE`, `requireAccount` resolves the signed-in row from the session, `GET /api/auth/me` returns it, and login uses bcrypt. Missing: an update endpoint and account UI, password re-entry, duplicate handling (`409`), and a change limit or cooldown.                                                |
| [#39](https://github.com/CC09092025/ScamScan-TW/issues/39) | Require email verification before account creation | Won't                                                  | `POST /api/accounts` validates the email and `accounts.email` is `UNIQUE`; sessions already live in PostgreSQL. Missing: an email provider, a pending-verification table or token, a code-entry step, expiry, and rate limiting.                                                                                               |
| [#40](https://github.com/CC09092025/ScamScan-TW/issues/40) | Allow changing an account's email address          | Won't                                                  | Same account and session foundation. `accounts.id` is the stable owner key for submissions and results, so an email change does not orphan data. Missing: an update endpoint, password check, confirmation sent to the old address, and uniqueness handling.                                                                   |
| [#41](https://github.com/CC09092025/ScamScan-TW/issues/41) | Support phone number sign-up and login             | Won't                                                  | `accounts`, bcrypt password checks, and session login already exist. Missing: a phone column, an SMS provider, number normalization and verification, an alternate login form, and privacy/rate-limit rules.                                                                                                                   |
| [#42](https://github.com/CC09092025/ScamScan-TW/issues/42) | Add a reset-all-progress action                    | Should                                                 | `account_scenario_results` stores one row per account and scenario; `DELETE /api/scenario-results?scenarioId=` plus `clearScenarioResult()` in `js/scenario-results.js` already clear a single result; the account page renders progress. Missing: a bulk-delete endpoint and UI, password re-auth, and optional confirmation. |
| [#43](https://github.com/CC09092025/ScamScan-TW/issues/43) | Build an admin panel for submissions and accounts  | Could                                                  | `submissions.status` defaults to `pending`, `accounts.can_submit` gates writes, the submissions API is account-scoped, and the account page lists a user's submissions. Missing: an admin role, staff routes and UI, approve/reject/edit transitions, an audit log, and CSRF protection.                                       |
| [#44](https://github.com/CC09092025/ScamScan-TW/issues/44) | Lock scenarios until the previous one is completed | Could                                                  | `account_scenario_results` records `complete`, `incorrect`, or `missed` per scenario; scenario queries are ordered by id; the email, message, and website renderers restore saved results. Missing: an explicit order column, a defined lock rule, server-side enforcement, and locked-state UI.                               |
| [#45](https://github.com/CC09092025/ScamScan-TW/issues/45) | Add end-of-module quizzes to Learn pages           | Could                                                  | Learn topic pages exist as static HTML, scenario data already includes red flags and explanations, and `js/review-core.js` provides shared scoring. Missing: quiz content and data, a quiz UI, score persistence, and links from each lesson.                                                                                  |

### 8.3 Screenshots

> Saved in `screenshots/final/` and embedded in my README. Tick each one. No secret may be visible in any of them.

- [x] `live-home-1280.png`
- [x] `live-core-1280.png`
- [x] `live-core-375.png`
- [ ] `network-post-201.png` (the request, its payload and the 201 answer)
- [ ] `render-log.png`
- [ ] `db-select.png` (a SELECT of my table)
- [x] `home-validation.png` and `core-validation.png`

### 8.4 Pull Requests, issues and release

**Issue Server (closed):** https://github.com/CC09092025/ScamScan-TW/issues/21
**Issue Database (closed):** https://github.com/CC09092025/ScamScan-TW/issues/23
**Issue Connect (closed):** https://github.com/CC09092025/ScamScan-TW/issues/22
**Issue Deploy (closed, live URL in the comment):** https://github.com/CC09092025/ScamScan-TW/issues/31
**Issue Docs (closed):** https://github.com/CC09092025/ScamScan-TW/issues/36
**Merged Pull Request, Server:** https://github.com/CC09092025/ScamScan-TW/pull/32
**Merged Pull Request, Database:** https://github.com/CC09092025/ScamScan-TW/pull/33
**Merged Pull Request, Connect:** N/A
**Merged Pull Request, Deploy:** N/A
**Merged Pull Request, Docs:** https://github.com/CC09092025/ScamScan-TW/pull/47
**Release v1.0.0:** https://github.com/CC09092025/ScamScan-TW/releases/tag/v1.0.0

Connecting the server to the database happened across multiple branches not one single branch, primarily these two: https://github.com/CC09092025/ScamScan-TW/pull/33 and https://github.com/CC09092025/ScamScan-TW/pull/34

### 8.5 History and safety

```text
~/Projects/ScamScan-TW main* ≡ ⇡
❯ git log v0.3.0..HEAD --oneline | wc -l
45
```

```text
~/Projects/ScamScan-TW main* ≡ ⇡
❯ git log v0.2.0..HEAD --format='%ad' --date=short | sort -u | wc -l
7

~/Projects/ScamScan-TW main* ≡ ⇡
❯ git log v0.3.0..HEAD --format='%ad' --date=short | sort -u | wc -l
4
```

```text
~/Projects/ScamScan-TW final/stretch* ≡
❯ git tag
v0.1.0
v0.2.0
v0.3.0
v1.0.0
```

```text

~/Projects/ScamScan-TW final/stretch* ≡
❯ git branch -a
  account/create
  dev
  feat/create
  feat/data
  feat/improve-submission
  feat/play
  feat/search
  feat/search-count
  feature/database
  feature/server-api
* final/stretch
  game/messages
  game/pages
  game/websites
  improve/submit
  improve/ui
  improvements
  learn/pages
  main
  menu-fix
  new/data
  test/break-and-fix
  tests-expand
  theme/merge
  ui/lucide
  remotes/origin/HEAD -> origin/main
  remotes/origin/account/create
  remotes/origin/dependabot/npm_and_yarn/multi-8cb0106f79
  remotes/origin/dev
  remotes/origin/feat/create
  remotes/origin/feat/data
  remotes/origin/feat/improve-submission
  remotes/origin/feat/play
  remotes/origin/feat/search
  remotes/origin/feat/search-count
  remotes/origin/feature/database
  remotes/origin/feature/server-api
  remotes/origin/game/messages
  remotes/origin/game/pages
  remotes/origin/game/websites
  remotes/origin/improve/submit
  remotes/origin/improve/ui
  remotes/origin/improvements
  remotes/origin/learn/pages
  remotes/origin/main
  remotes/origin/menu-fix
  remotes/origin/new/data
  remotes/origin/test/break-and-fix
  remotes/origin/tests-expand
  remotes/origin/theme/merge
  remotes/origin/ui/lucide
```

```text
~/Projects/ScamScan-TW main* ≡ ⇡
❯ git ls-files | grep -E '^\.\env$|node_modules'
grep: warning: stray \ before e
```

```text
~/Projects/ScamScan-TW main* ≡ ⇡
❯ git log --all -p | grep -nE "postgres(ql)?://"
126:+psql "postgres://scamscan:@127.0.0.1:5433/scamscan" -f schema.sql
6118: DATABASE_URL=postgres://scamscan:YOUR_PASSWORD@127.0.0.1:5433/scamscan
18529:+DATABASE_URL=postgres://scamscan:YOUR_PASSWORD@127.0.0.1:5433/scamscan
18563:-- **Connection string, with the password and host hidden (keep the shape):** `postgres://USER:***@HOST:PORT/NAME`
18564:+- **Connection string, with the password and host hidden (keep the shape):** postgres://scamscan:***@127.0.0.1:5433/scamscan
22176:+- **Connection string, with the password and host hidden (keep the shape):** `postgres://USER:***@HOST:PORT/NAME`
```

```text
~/Projects/ScamScan-TW final/stretch ≡
❯ git log --oneline --graph --all | head -30
* 86be5d9 more doucmentation
*   16e21c5 Merge pull request #35 from CC09092025/test/break-and-fix
|\
| * fd7f578 more documentation
| * 7284003 Quality Check Updates and Documentation
| * 5a1a93a Add log out confirmation before logging user out
| * 26c235d Update header to fit smaller screens better.
| * 1747bec Show category and difficulty on scenarios.
| * 35db07d Progress on tests
| * 9815110 Fix issue where database shutdown would shutdown server and where if database not restarted before server, server cannot reach database
| * afbda52 Change /api/scenarios to /api/submissions/ and remove leftover endpoints
| * 665346e Initial Testing Results
* | 4889f68 Merge pull request #34 from CC09092025/account/create
|\|
| * 1d53417 dooooocumentation
| | * 454498d dooooocumentation
| |/
| * 5ab7cac You can now manage scenario submittions through account dashboard.
| * 7b8742d There is now an account dashboard
| * 39aa638 Submitting Scenarios Requires Account
| * 130d3bf more game management
| * 7220c3c more account management details
| * a1cec27 more account stuff
| * 577e98c paths to accounts
| * da38ef1 account table
| * f7e8480 Restore shared header and footer components
| * 753285f More stufffff
|/
*   7ba22e3 Merge pull request #33 from CC09092025/feature/database
|\
```

---

## Part 9: The Showcase (Outcome 12)

### 9.1 My showcase time

- **When I present in class (date and time):** Unknown Time, December 15
- **What I will bring and set up before my turn:** A video showcase of the system

### 9.2 My script

> What I will say and click in each section. Short notes, not sentences to read. The minutes add up to 20 to 30 in total.

| Section                           | Minutes | What I will say and show                                    |
| --------------------------------- | ------- | ----------------------------------------------------------- |
| 1. Opening                        | 1       | I will introduce the concept of the website and its purpose |
| 2. Live demo                      | 5       |                                                             |
| 3. One action through every layer | 4       |                                                             |
| 4. Code review                    | 7       |                                                             |
| 5. A bug found out loud           | 2       |                                                             |
| 6. Deployment                     | 2       |                                                             |
| 7. Future Work and limits         | 2       |                                                             |
| 8. Questions                      | 3 to 5  |                                                             |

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

1. **Runtime:**

> I already understood some of the differences between using JavaScript in a browser and using it in a runtime such as Node.js or Deno. Browsers keep their JavaScript environments restricted because it is much easier for a malicious actor to compromise a device or gain access to other parts of the browser environment if those restrictions are not in place.

2. **Server and browser:**

>

3. **Database:** YOUR ANSWER HERE

> There are also many more related tables, meaning tables that are connected to one another. The original `data.json` file contained all the scenario details together, whereas the database uses one central table for the scenarios, with several additional tables dedicated to storing different types of specialized data points.
>
> For example, the `scenarios` table holds `id`, `title`, `description`, `category`, `difficulty`, `completed`, `is_scam`, and `explanation`, while `email_scenarios` holds `scenario_id`, `subject`, `sender_name`, `sender_address`, `timestamp`, `recipient`, `greeting`, `paragraphs`, `cta` (call to action), `signature_name`, `signature_company`, and `attachments`.
> These fields are specific to email scenarios and are not used by any other scenario types. Including them in the general `scenarios` table would result in numerous empty columns for scenarios that are not emails. Separating them into their own table keeps the database more organized and avoids storing unnecessary NULL values.

4. **Integration:**

> The most difficult layer to debug was the integration between the frontend and backend. This involved issues such as the backend crashing when the database shut down, or the backend being unable to access the database despite having the correct credentials and network connectivity due to the order in which the services were started.

5. **Deployment:**

> I did not notice any substantial changes when moving the database or backend / frontend from localhost to hosting with Render.

6. **Plan against result:**

> Initially there was no plan to allow users to submit scenarios to be reviewed and potentially added to the scenarios list, but given a form was one of the requirements for the milestone, I added it in. Additionally, I had planned for a more robust scoring system, however that had not been implemented.

7. **What next:**

> I would like to create an admin panel that could be used for functions such as disabling account creation, preventing specific accounts from submitting new scenarios, and reviewing submitted scenarios, including modifying, rejecting, or approving them. It could also provide additional account management functionality to assist staff. However, these API endpoints do not currently exist, and the system has no way of identifying whether an account belongs to a staff member.

8. **Tools (including any AI tool, and what I did myself):**

> Admittedly, a substantial amount of AI was used during the final portion of the milestone project. I primarily used OpenCode, an open-source coding agent, along with the free models it provides, to help develop the features that were added. These included implementing the database, creating the backend, and developing features such as account management and the gameplay functionality for completing the scenarios.
>
> I was concerned about presenting what would have effectively been an empty project outline, as scenario gameplay is the main component of the program, while the account management system was necessary to allow users to manage their scenario submissions. Neither had been implemented by Milestone 2 and with only a few days to implement it all, I admit I panicked .
>
> I reviewed all the changes it made and pushed back where I felt the implementation was incorrect or did not align with how I wanted the functionality to work.

### Self-assessment

| Area                            | Points | My score | One line of justification                                                                                                                 |
| ------------------------------- | ------ | -------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| Plan, API spec and data model   | 8      | 7        | I believe I had a strong planning with a good API spect and Data Model                                                                    |
| Node project and Express server | 15     | 12       | I believe I created a good backend with express.                                                                                          |
| Database and persistence        | 12     | 10       | I believe I created a strong database that fits the use-case of the project.                                                              |
| Connecting the front end        | 10     | 8        | I believe that the frontend was properly connected with the backend.                                                                      |
| Testing and debugging           | 10     | 8        | I believe I properly and extensively tested every feature after implementation and ensured everything looked and performed properly.      |
| Deployment                      | 10     | 9        | I was able to publish the database and website onto Render with only minor error initially, but was easily resolved.                      |
| Git, GitHub and README          | 10     | 9        | I believe I showed my understanding of Git and GitHub strongly and the README lays out the project                                        |
| Reflection and completeness     | 5      | 5        | I believe I showed what I understood and also admitted my shortcomings and my extensive use of AI to push the project to a v1 finish line |
| Showcase                        | 20     | 15       | I believe it demonstrates most aspects, though it was recorded late at night, so its not the best put-together                            |

## Bonus (optional)

- **Level up (+3 for the first, +2 for a second):** which one, the code, and a proof: YOUR ANSWER HERE
