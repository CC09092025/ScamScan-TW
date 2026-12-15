# ScamScan-TW

**Learn to spot a scam before it costs you.**

ScamScan is an interactive scam-awareness platform. It teaches the warning signs behind phishing emails, shady websites, and suspicious text messages, then lets you practise on realistic examples and see exactly what gave each one away.

![Node.js](https://img.shields.io/badge/Node.js-22-339933?logo=nodedotjs&logoColor=white)
![Express](https://img.shields.io/badge/Express-5-000000?logo=express&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)
![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-4-06B6D4?logo=tailwindcss&logoColor=white)
![Vite](https://img.shields.io/badge/Vite-8-646CFF?logo=vite&logoColor=white)

**Live site:** [https://scamscan-tw.onrender.com](https://scamscan-tw.onrender.com) (hosted on Render)

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Showcase](#showcase)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [1. Clone the repository](#1-clone-the-repository)
  - [2. Install dependencies](#2-install-dependencies)
  - [3. Configure the environment](#3-configure-the-environment)
  - [4. Create the database](#4-create-the-database)
  - [5. Load the schema](#5-load-the-schema)
  - [6. Seed scenario data](#6-seed-scenario-data)
  - [7. Run the app](#7-run-the-app)
- [Available Scripts](#available-scripts)
- [Environment Variables](#environment-variables)
- [API Reference](#api-reference)
- [Database](#database)
- [Frontend Pages](#frontend-pages)
- [Development Notes](#development-notes)
- [Testing and CI](#testing-and-ci)
- [Deployment](#deployment)
- [Troubleshooting](#troubleshooting)
- [Known Limitations](#known-limitations)
- [Future Work](#future-work)
- [Contributing](#contributing)
- [Credits](#credits)
- [Disclaimer](#disclaimer)
- [License](#license)

---

## Overview

Most scams do not exploit a software bug. They exploit a person: a deadline that feels real, a sender who looks familiar, a link that almost matches the right domain. ScamScan is built around that idea.

The app has two halves:

- **Learn** explains how a category of scam works and what to watch for.
- **Play** puts you inside a realistic scenario rendered as an email client, a text-message thread, or a web page. You decide whether it is a scam or legitimate, mark the parts that look suspicious, and get scored feedback plus a plain-language explanation.

Signed-in users get their progress saved per scenario, can review it from the account page, and can submit their own scenarios for review.

ScamScan was developed as a Web Development course project. See [docs/final/final_notebook.md](docs/final/final_notebook.md) for the full project notebook.

---

> **Mission**: Help people become more skeptical and better at spotting social engineering attacks.

- **Interactive scenario review** for three formats:
  - Email, with sender details, paragraphs, call-to-action buttons, and attachments.
  - Text-message conversations, rendered message by message.
  - Websites, rendered from structured page blocks.
- **Learn and Play paths** for each scam topic, plus category hubs.
- **Scored feedback**: the app checks your scam/legitimate verdict and the specific parts you flagged, then reports whether you were correct, missed something, or selected something harmless.
- **Explanations and red flags** for every scenario, so a wrong answer teaches something.
- **Accounts and sessions**: register, log in, log out, and stay signed in with a PostgreSQL-backed session.
- **Per-user progress**: results are saved per account and scenario; replaying a scenario updates the saved result.
- **Scenario submissions**: signed-in users can draft, edit, and delete their own submissions while they are pending review.
- **Dark mode** that follows the operating system on first visit and remembers your choice.
- **Responsive layout** with a mobile navigation menu.
- **Shared header and footer** loaded at runtime, with active-link highlighting.
- **Multi-page Vite build**: every folder containing an `index.html` becomes its own page.

---

---

<table>
<tr>
<td width="50%" valign="top"><img src="docs/images/home.png" alt="ScamScan home page" width="100%"><p align="center"><sub><b>Home.</b> Hero, topic lists, and how a round works.</sub></p></td>
<td width="50%" valign="top"><img src="docs/images/learn.png" alt="ScamScan learn hub" width="100%"><p align="center"><sub><b>Learn.</b> Educational content by topic.</sub></p></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="docs/images/play.png" alt="ScamScan play hub" width="100%"><p align="center"><sub><b>Play.</b> Practise one scenario type at a time.</sub></p></td>
<td width="50%" valign="top"><img src="docs/images/about.png" alt="ScamScan about page" width="100%"><p align="center"><sub><b>About.</b> The problem the project addresses.</sub></p></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="docs/images/learnEmail.png" alt="Email lesson page" width="100%"><p align="center"><sub><b>Email lesson.</b> What to look for in a message.</sub></p></td>
<td width="50%" valign="top"><img src="docs/images/playEmailPlaceholder.png" alt="Email scenario review" width="100%"><p align="center"><sub><b>Email scenario.</b> Read, judge, and mark the suspicious parts.</sub></p></td>
</tr>
</table>

---

## Tech Stack

### Application

| Technology                                                           | Role                                                                              |
| -------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| HTML5                                                                | Page structure. Each page is a static `index.html` entry point.                   |
| CSS3 + [Tailwind CSS 4](https://tailwindcss.com/)                    | Styling, design tokens, and dark-mode variants.                                   |
| JavaScript (ES modules)                                              | Rendering, scenario review logic, auth UI, theme handling. No frontend framework. |
| [Lucide](https://lucide.dev/)                                        | Consistent SVG icon set.                                                          |
| [Vite 8](https://vite.dev/)                                          | Development server, `/api` proxy, and multi-page production build.                |
| [Node.js](https://nodejs.org/)                                       | Runtime for the server and tooling.                                               |
| [Express 5](https://expressjs.com/)                                  | REST API, static file serving, and middleware.                                    |
| [PostgreSQL](https://www.postgresql.org/)                            | Scenarios, accounts, submissions, saved results, and sessions.                    |
| [`pg`](https://node-postgres.com/)                                   | PostgreSQL client and connection pool.                                            |
| [`express-session`](https://github.com/expressjs/session)            | Session middleware.                                                               |
| [`connect-pg-simple`](https://github.com/voxpelli/connect-pg-simple) | Stores sessions in PostgreSQL.                                                    |
| [`bcrypt`](https://github.com/kelektiv/node.bcrypt.js)               | Password hashing.                                                                 |
| [`dotenv`](https://github.com/motdotla/dotenv)                       | Loads `.env` configuration into the server.                                       |

### Development tooling

| Tool                                                                                       | Role                                                          |
| ------------------------------------------------------------------------------------------ | ------------------------------------------------------------- |
| [Prettier](https://prettier.io/)                                                           | Consistent formatting.                                        |
| [prettier-plugin-tailwindcss](https://github.com/tailwindlabs/prettier-plugin-tailwindcss) | Sorts Tailwind utility classes.                               |
| [ESLint](https://eslint.org/)                                                              | JavaScript linting.                                           |
| [eslint-plugin-perfectionist](https://perfectionist.dev/)                                  | Enforces alphabetical import, named-import, and object order. |
| [nodemon](https://nodemon.io/)                                                             | Restarts the server during development.                       |

---

## Architecture

ScamScan is a traditional multi-page app with a JSON API. There is no frontend framework and no client-side router: each page is its own HTML document.

```yaml
services:
  postgres:
    image: postgres:16-alpine
    container_name: scamscan-postgres
    restart: unless-stopped
    environment:
      POSTGRES_USER: scamscan
      POSTGRES_PASSWORD:
      POSTGRES_DB: scamscan
    ports:
      - "127.0.0.1:5433:5432"
    volumes:
      - scamscan-postgres-data:/var/lib/postgresql/data
volumes:
  scamscan-postgres-data: null
```

┌────────────────────┐ /api/* (dev proxy) ┌─────────────────────┐
│ Browser │ ───────────────────────────► │ Express server │
│ HTML / CSS / JS │ ◄─────────────────────────── │ server/index.js │
└─────────┬──────────┘ JSON responses └──────────┬──────────┘
│ │ pg
│ static assets ▼
┌─────────▼──────────┐ ┌─────────────────────┐
│ Vite dev server │ │ PostgreSQL │
│ or dist/ (prod) │ │ scenarios, accounts │
└────────────────────┘ │ submissions, results│
│ sessions │
└─────────────────────┘

````

- In **development**, Vite serves the pages and proxies `/api` to the Express server (`http://localhost:${PORT || 3000}`).
- In **production**, `npm run build` writes the site to `dist/`, and Express serves it with `express.static`. The same server hosts the API, so there is one origin and one port.
- **Sessions** are stored in PostgreSQL. The browser holds an `HttpOnly` cookie; the account is always resolved from the session on the server, never from a client-supplied id.

---

## Project Structure

```text
ScamScanTW/
├── index.html                    # Home page
├── about/                        # About page
├── account/                      # Account page (submissions + progress)
├── login/                        # Log in / sign up page
├── submit/                       # Submit or edit a scenario
├── learn/                        # Learn hub + topic pages
│   ├── index.html
│   ├── email/
│   ├── investments/
│   ├── job-offers/
│   ├── online-listings/
│   ├── phone-calls/
│   ├── qr-codes/
│   ├── social-media/
│   ├── text-messages/
│   └── websites/
├── play/                         # Play hub + scenario category pages
│   ├── index.html
│   ├── email/
│   ├── investments/
│   ├── job-offers/
│   ├── online-listings/
│   ├── phone-calls/
│   ├── qr-codes/
│   ├── social-media/
│   ├── text-messages/
│   └── websites/
├── js/                           # Frontend modules
│   ├── components.js             # Loads header/footer, icons, mobile menu
│   ├── theme.js                  # Light/dark theme toggle
│   ├── auth-nav.js               # Signed-in header state
│   ├── data-loader.js            # Fetches scenarios from the API
│   ├── email-renderer.js         # Email scenario page controller
│   ├── search.js                 # Learn/Play list filtering
│   ├── email-selector.js         # Selectable email parts
│   ├── email-review.js           # Email scoring and feedback
│   ├── message-*.js              # Text-message rendering and review
│   ├── website-*.js              # Website rendering and review
│   ├── review-core.js            # Shared review outcomes and scoring
│   ├── scenario-results.js       # Save/load/clear per-user progress
│   ├── account.js                # Account page logic
│   └── validateItem.js           # Submission validation used by the server
├── public/components/            # header.html, footer.html (fetched at runtime)
├── src/input.css                 # Tailwind entry point and design tokens
├── css/output.css                # Generated Tailwind output (gitignored)
├── server/
│   ├── index.js                  # Express app and REST API
│   └── seed.js                   # Loads scenario JSON into PostgreSQL
├── schema.sql                    # Database schema
├── seed.sql                      # Ready-to-run SQL seed data
├── vite.config.mjs               # Multi-page build + /api dev proxy
├── eslint.config.mjs
├── .prettierrc
├── .env.example
├── docs/                         # Design docs, notebooks, screenshots
└── .github/workflows/test.yaml   # CI build
````

> `public/scenarios/<category>/data.json` is read by `server/seed.js`. Those JSON files are not included in this repository; use `seed.sql` or add them yourself if you want to seed from JSON.

---

## Getting Started

### Prerequisites

- **Node.js 20.12+** (Node 22 is what CI uses)
- **npm** (included with Node.js)
- **PostgreSQL 14+** (the project was developed against PostgreSQL 16)

Optional:

- **Docker**, if you want to run PostgreSQL in a container.
- **psql**, the PostgreSQL command-line client.

### 1. Clone the repository

````bash
git clone https://github.com/CC09092025/ScamScan-TW.git
cd ScamScan-TW

### 2. Install dependencies

```bash
npm install

# 3. Set up environment variables
cp .env.example .env
# Edit .env with your credentials (DATABASE_URL, SESSION_SECRET)

# 3. Start the database
docker compose up -d  # or start scamscan-postgres manually

# 4. Run schema + seed
psql "$DATABASE_URL" -f schema.sql
node server/seed.js

# 5. Start the servers
npm run dev      # Vite on port 5173
npm run server   # Express on port 5000

# 6. Open the app
open http://localhost:5173
````

### 3. Configure the environment

Copy the example file and edit the values:

```bash
cp .env.example .env
```

```dotenv
DATABASE_URL=postgres://scamscan:YOUR_PASSWORD@127.0.0.1:5433/scamscan
DATABASE_SSL=false
SESSION_SECRET=replace-me-with-a-long-random-string
```

- Replace `YOUR_PASSWORD` with your PostgreSQL password.
- Replace `SESSION_SECRET` with a long random value. For example: `openssl rand -hex 32`.
- `PORT` is optional and defaults to `3000`. If you change it, the Vite proxy follows it automatically.

See [Environment Variables](#environment-variables) for details.

### 4. Create the database

Use an existing PostgreSQL server, or start one with Docker. The example `.env` assumes the database is exposed on port **5433**; adjust the connection string if yours uses `5432`.

```bash
docker run --name scamscan-db \
  -e POSTGRES_USER=scamscan \
  -e POSTGRES_PASSWORD=scamscan \
  -e POSTGRES_DB=scamscan \
  -p 5433:5432 \
  -d postgres:16
```

If you are using a local PostgreSQL installation instead, create a database and user with `psql` or `createdb`.

### 5. Load the schema

```bash
export DATABASE_URL="postgres://scamscan:scamscan@127.0.0.1:5433/scamscan"
psql "$DATABASE_URL" -f schema.sql
```

The server also creates its `session` table automatically on startup if it is missing.

### 6. Seed scenario data

The repository includes a SQL seed with the full scenario set:

```bash
psql "$DATABASE_URL" -f seed.sql
```

Alternatively, if you have scenario JSON in `public/scenarios/<category>/data.json`, use the Node seeder:

```bash
npm run seed

# Clear the scenario tables first and reseed
npm run seed -- --reset
```

The Node seeder refuses to run when scenarios already exist, unless `--reset` is passed. It seeds the `email`, `text-messages`, and `websites` categories.

> Seed data only covers scenarios. Create an account through the site (or `POST /api/accounts`) to try saved progress and submissions.

### 7. Run the app

**Development** uses three processes. Open three terminals:

```bash
# Terminal 1: API server (nodemon restarts on changes)
npm run server:dev
```

```bash
# Terminal 2: Tailwind CSS watch
npm run tailwind
```

```bash
# Terminal 3: Vite dev server
npm run dev
```

Then open the URL Vite prints, normally [http://localhost:5173](http://localhost:5173).

`css/output.css` is generated and gitignored. If you do not need live CSS rebuilds, run `npm run tailwind:build` once and skip terminal 2. If the site looks unstyled, the stylesheet has not been generated yet.

**Production-style run** (Express serves the built site):

```bash
npm run build
npm start
```

Then open [http://localhost:3000](http://localhost:3000).

---

## 📁 Project Structure

| Command                  | Description                                                                           |
| ------------------------ | ------------------------------------------------------------------------------------- |
| `npm run dev`            | Starts the Vite development server.                                                   |
| `npm run server`         | Starts the Express server with `node server/index.js`.                                |
| `npm run server:dev`     | Starts the Express server with nodemon.                                               |
| `npm run seed`           | Seeds scenarios from `public/scenarios/*/data.json`. Use `-- --reset` to clear first. |
| `npm run start`          | Alias for `npm run server`. Serves `dist/` plus the API.                              |
| `npm run build`          | Builds minified Tailwind CSS and the Vite production bundle.                          |
| `npm run preview`        | Previews the Vite production build locally.                                           |
| `npm run tailwind`       | Watches `src/input.css` and rebuilds `css/output.css` on change.                      |
| `npm run tailwind:build` | Builds a minified `css/output.css` once.                                              |

Formatting and linting are configured but not exposed as npm scripts:

```bash
npx prettier --write .
npx eslint .
```

---

## Environment Variables

| Variable         | Required          | Default       | Description                                                                                |
| ---------------- | ----------------- | ------------- | ------------------------------------------------------------------------------------------ |
| `DATABASE_URL`   | Yes               | —             | PostgreSQL connection string, e.g. `postgres://user:password@host:5432/dbname`.            |
| `DATABASE_SSL`   | No                | `false`       | Set to `true` for hosted databases that require SSL. Uses `rejectUnauthorized: false`.     |
| `SESSION_SECRET` | Yes in production | Dev fallback  | Secret used to sign the session cookie. The server warns if it is missing.                 |
| `PORT`           | No                | `3000`        | Express port. Vite proxies `/api` to this port in development.                             |
| `NODE_ENV`       | No                | `development` | Set to `production` to enable `trust proxy` and `Secure` session cookies (requires HTTPS). |

---

## API Reference

All endpoints return JSON. Errors use a consistent shape:

```json
{
  "error": "Invalid email or password.",
  "message": "Invalid email or password."
}
```

Validation errors may also include a `field` property naming the offending input.

Authentication uses a session cookie (`connect.sid`, `HttpOnly`, `SameSite=Lax`, 7-day lifetime). Send it with `curl -b cookies.txt` after logging in.

### Accounts and sessions

| Method | Path               | Auth | Description                                       |
| ------ | ------------------ | ---- | ------------------------------------------------- |
| POST   | `/api/accounts`    | No   | Register an account.                              |
| POST   | `/api/auth/login`  | No   | Log in and create a session.                      |
| POST   | `/api/auth/logout` | No   | Destroy the current session and clear the cookie. |
| GET    | `/api/auth/me`     | Yes  | Return the signed-in account.                     |

**`POST /api/accounts`**

```json
{
  "username": "demo_user",
  "email": "demo@example.com",
  "password": "correct-horse"
}
```

- Username: 3–50 characters, letters, numbers, `_`, `-`, or `.`.
- Password: at least 8 characters.
- Success: `201` with `{ id, username, email, can_submit, created_at, last_login }`.
- Errors: `400` invalid input, `409` username or email already registered.

**`POST /api/auth/login`**

```json
{ "email": "demo@example.com", "password": "correct-horse" }
```

- Success: `200` with the public account fields and a session cookie.
- Errors: `400` missing field, `401` invalid credentials.

**Example: register, log in, and reuse the cookie**

```bash
BASE=http://localhost:3000

curl -i -X POST "$BASE/api/accounts" \
  -H "Content-Type: application/json" \
  -d '{"username":"demo_user","email":"demo@example.com","password":"correct-horse"}'

curl -i -c cookies.txt -X POST "$BASE/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"demo@example.com","password":"correct-horse"}'

curl -s -b cookies.txt "$BASE/api/auth/me"
```

### Scenarios

| Method | Path             | Auth | Description                                                |
| ------ | ---------------- | ---- | ---------------------------------------------------------- |
| GET    | `/api/scenarios` | No   | List scenarios by type, optionally filtered by difficulty. |

Query parameters:

| Parameter    | Required | Values                                              |
| ------------ | -------- | --------------------------------------------------- |
| `type`       | Yes      | `email`, `text-messages` (alias `text`), `websites` |
| `difficulty` | No       | `easy`, `medium`, `hard` (case-insensitive)         |

```bash
curl -s "$BASE/api/scenarios?type=email&difficulty=easy"
```

Each item has shared fields plus a type-specific object:

```json
{
  "id": 1,
  "title": "Remote Position Inquiry",
  "description": "A recruiter reaches out about an unusually attractive work-from-home opportunity.",
  "category": "Employment",
  "difficulty": "Easy",
  "completed": false,
  "isScam": true,
  "email": {
    "subject": "Remote Position - $45/hr, No Experience Needed",
    "senderName": "Daniel Hughes",
    "senderAddress": "d.hughes.recruiting@gmail.com",
    "timestamp": "Mon, Nov 3, 2026, 9:14 AM",
    "recipient": "robert.miller@example.com",
    "greeting": "Hello Robert,",
    "paragraphs": ["..."],
    "cta": null,
    "signatureName": "Daniel Hughes",
    "signatureCompany": "Northbridge Talent Group",
    "attachments": [{ "name": "Job_Offer_Details.pdf.exe", "size": "212 KB" }]
  },
  "redFlags": [
    {
      "field": "senderAddress",
      "reason": "The recruiter uses a personal Gmail address rather than a verifiable company domain."
    }
  ],
  "explanation": "This is a fake cheque employment scam...",
  "bonusResponses": {
    "prompt": "...",
    "responses": [{ "tier": "...", "text": "...", "explanation": "..." }]
  }
}
```

The type-specific key is `email` for email, `conversation` for text messages, and `page` for websites.

- Errors: `400` missing `type` or invalid difficulty, `404` unsupported type.

### Scenario results (per-user progress)

All routes require a signed-in account. Rows are always scoped to the session's account.

| Method | Path                    | Description                                  |
| ------ | ----------------------- | -------------------------------------------- |
| GET    | `/api/scenario-results` | List saved results. Optional `?scenarioId=`. |
| POST   | `/api/scenario-results` | Save or replace a result for one scenario.   |
| DELETE | `/api/scenario-results` | Clear one result. Requires `?scenarioId=`.   |

**`POST /api/scenario-results`**

```json
{
  "scenarioId": 1,
  "outcome": "complete",
  "details": {
    "verdict": "scam",
    "selectedPartIds": ["senderAddress", "paragraph-2"],
    "bonusResponseTier": "strong"
  }
}
```

- `outcome` must be `complete`, `incorrect`, or `missed`.
- `details` is normalized: `verdict` must be `scam` or `safe`; `selectedPartIds` is an array of strings (max 200); `bonusResponseTier` is optional.
- One row exists per account and scenario. Replaying a scenario upserts the previous row.
- Success: `201` with `{ scenarioId, outcome, details, completedAt }`.
- Errors: `400` invalid input, `401` not authenticated, `404` scenario not found.

### Submissions

All routes require a signed-in account. Creating and editing also require `can_submit = true`.

| Method | Path                   | Description                                      |
| ------ | ---------------------- | ------------------------------------------------ |
| GET    | `/api/submissions`     | List the caller's submissions, newest first.     |
| GET    | `/api/submissions/:id` | Get one of the caller's submissions.             |
| POST   | `/api/submissions`     | Create a submission.                             |
| PUT    | `/api/submissions/:id` | Update a submission while it is still `pending`. |
| DELETE | `/api/submissions/:id` | Delete one of the caller's submissions.          |

**Submission body**

```json
{
  "scenarioName": "Suspicious invoice",
  "scenarioType": "email",
  "description": "A supplier asks to change banking details.",
  "body": "Full scenario text...",
  "difficulty": "medium",
  "verdict": "scam",
  "emailSenderName": "Dana Kessler",
  "emailSenderAddress": "dana@example.com",
  "emailReplyToAddress": "billing@example.com",
  "attachments": ["invoice.pdf"],
  "button": { "label": "Pay invoice", "url": "https://example.com/pay" }
}
```

- Required: `scenarioName` (≤100), `scenarioType`, `description` (≤300), `body`, `difficulty` (`easy`/`medium`/`hard`), `verdict` (`scam`/`legitimate`).
- Email scenarios also require `emailSenderName` and a valid `emailSenderAddress`.
- Optional email fields: `emailReplyToAddress`, `attachments` (file names only), and `button` (label and URL must be supplied together; URL must start with `http://` or `https://`).
- Success: `201` with the stored row.
- Errors: `400` validation failure, `401` not authenticated, `403` account may not submit, `404` submission not found or not editable, `500` database error.

---

## Database

The schema lives in [`schema.sql`](schema.sql). It separates shared scenario data from format-specific content so a scenario can be an email, a text conversation, or a website without nullable columns for every format.

### Scenario tables

| Table                    | Purpose                                                                                             |
| ------------------------ | --------------------------------------------------------------------------------------------------- |
| `scenarios`              | Shared metadata: title, description, topic category, difficulty, scam/legitimate flag, explanation. |
| `email_scenarios`        | Email header, body paragraphs, CTA, signature, and attachments (JSONB).                             |
| `text_scenarios`         | Conversation header: sender name, number, date label.                                               |
| `text_messages`          | One row per message, with direction, timestamp, and stable message key.                             |
| `text_message_sentences` | Ordered sentences that make up each message.                                                        |
| `website_scenarios`      | Page URL and title.                                                                                 |
| `website_blocks`         | Ordered page blocks with a type and JSONB content.                                                  |
| `scenario_red_flags`     | The suspicious `field` ids and the reason each one is suspicious.                                   |
| `bonus_responses`        | Optional follow-up prompt for a scenario.                                                           |
| `bonus_response_options` | Tiered responses and explanations for the prompt.                                                   |

### Account and activity tables

| Table                      | Purpose                                                                                    |
| -------------------------- | ------------------------------------------------------------------------------------------ |
| `accounts`                 | Username, unique email, bcrypt password hash, timestamps, and the `can_submit` gate.       |
| `submissions`              | User-submitted scenarios awaiting review, with `pending` status and JSONB `specific_data`. |
| `account_scenario_results` | One row per account and scenario: `outcome`, JSONB `details`, completion time.             |
| `session`                  | Created at runtime by the server for `connect-pg-simple` session storage.                  |

### Relationships

- `scenarios` has a one-to-one row in exactly one of `email_scenarios`, `text_scenarios`, or `website_scenarios`.
- `scenarios` has many `scenario_red_flags` and at most one `bonus_responses` entry.
- `text_scenarios` → many `text_messages` → many `text_message_sentences`.
- `website_scenarios` → many ordered `website_blocks`.
- `accounts` → many `submissions`.
- `accounts` → many `account_scenario_results`, each pointing at one `scenarios` row. The pair `(account_id, scenario_id)` is unique, and `outcome` is constrained to `complete`, `incorrect`, or `missed`.

> `scenarios.completed` is a legacy global flag. Per-account progress lives in `account_scenario_results`.

---

## Frontend Pages

| Route               | File                         | Auth required | Purpose                                                      |
| ------------------- | ---------------------------- | ------------- | ------------------------------------------------------------ |
| `/`                 | `index.html`                 | No            | Landing page with topic lists and a round walkthrough.       |
| `/learn/`           | `learn/index.html`           | No            | Learn hub.                                                   |
| `/learn/<topic>/`   | `learn/<topic>/index.html`   | No            | Topic lesson.                                                |
| `/play/`            | `play/index.html`            | No            | Play hub.                                                    |
| `/play/<category>/` | `play/<category>/index.html` | No            | Scenario list and interactive review for that category.      |
| `/about/`           | `about/index.html`           | No            | Project motivation and overview.                             |
| `/login/`           | `login/index.html`           | No            | Log in and sign up (toggle in one form).                     |
| `/account/`         | `account/index.html`         | Yes           | Account details, submissions, and progress by scenario type. |
| `/submit/`          | `submit/index.html`          | Yes           | Create a submission, or edit one with `?edit=<id>`.          |

The frontend modules mirror the three implemented scenario formats:

| Format        | API `type`      | Rendering modules                                             | Review modules      |
| ------------- | --------------- | ------------------------------------------------------------- | ------------------- |
| Email         | `email`         | `email-renderer.js`, `email-selector.js`, `email-main.js`     | `email-review.js`   |
| Text messages | `text-messages` | `message-renderer.js`, `message-main.js`                      | `message-review.js` |
| Websites      | `websites`      | `website-blocks.js`, `website-renderer.js`, `website-main.js` | `website-review.js` |

The shared outcome vocabulary and scoring logic live in `review-core.js`. Each format-specific review module imports them, and `scenario-results.js` imports only the outcome constants, so progress persistence does not pull in email UI code.

---

## Development Notes

- **Adding a page:** create a folder with an `index.html`. `vite.config.mjs` scans the project and adds every `index.html` to the build automatically (skipping `node_modules`, `dist`, `public`, `docs`, and `.git`).
- **Shared chrome:** header and footer live in `public/components/`. `js/components.js` fetches them into `#header` and `#footer`, initializes Lucide icons, highlights the active nav link, and wires the mobile menu.
- **Styling:** design tokens (colors, spacing, typography) are declared in `src/input.css` with Tailwind's `@theme`. Dark mode uses a `.dark` class on `<html>` and a custom variant.
- **Theme persistence:** `js/theme.js` reads `localStorage["scamscan-theme"]` and otherwise follows `prefers-color-scheme`.
- **Code style:** Prettier formats the code and sorts Tailwind classes. ESLint's perfectionist rules require alphabetical import and object-property order. Both configs are in the repo root.
- **API access:** the frontend always uses relative URLs such as `/api/scenarios`, so the same code works through the Vite proxy in development and against Express in production.

### Security notes

Implemented:

- Passwords are hashed with bcrypt and never returned by the API.
- Session ids are regenerated on login, cookies are `HttpOnly` and `SameSite=Lax`, and `Secure` is enabled in production.
- Account-scoped queries take the account id from the session, not from the request body.
- SQL uses parameterized queries.
- Submission write access is gated by `accounts.can_submit`.

Not implemented (by design, given the project scope):

- CSRF tokens
- Rate limiting or login throttling
- Email verification or password reset
- An admin review interface for submissions

---

## Testing and CI

There is no automated test suite in this repository. Behaviour was verified with the manual test plans and API checks documented in `docs/` (see the milestone and final notebooks), using `curl` and Insomnia.

The GitHub Actions workflow in [`.github/workflows/test.yaml`](.github/workflows/test.yaml) runs on pushes and pull requests to `main`:

1. Check out the repository.
2. Set up Node.js 22 with npm caching.
3. `npm ci`
4. Build Tailwind CSS.
5. `npm run build`

Before opening a pull request, it is a good idea to run the same checks locally:

```bash
npm ci
npm run build
npx eslint .
npx prettier --check .
```

---

## Deployment

The project is deployed on [Render](https://render.com) at [https://scamscan-tw.onrender.com](https://scamscan-tw.onrender.com).

A typical Render web service configuration:

| Setting       | Value                                                 |
| ------------- | ----------------------------------------------------- |
| Build command | `npm install && npm run build`                        |
| Start command | `npm run server`                                      |
| Environment   | `DATABASE_URL`, `DATABASE_SSL=true`, `SESSION_SECRET` |

For any production deployment:

- Set `NODE_ENV=production` so cookies are `Secure` and Express trusts the platform proxy.
- Serve over HTTPS, otherwise `Secure` cookies will not be stored.
- Point `DATABASE_URL` at a reachable PostgreSQL instance and set `DATABASE_SSL=true` if the provider requires SSL.
- Run `schema.sql` (and optionally `seed.sql`) against the production database once.
- Use a strong, unique `SESSION_SECRET`.

---

## Troubleshooting

| Symptom                                                         | Likely cause and fix                                                                                                            |
| --------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| Pages are unstyled                                              | `css/output.css` has not been generated. Run `npm run tailwind:build`, or keep `npm run tailwind` running.                      |
| `/api` requests return 404 or HTML in development               | The Express server is not running, or it is on a different port. Start `npm run server` and make sure `PORT` matches.           |
| `Failed to load scenario data`                                  | The API is unreachable, the scenario type is unsupported, or the database is empty. Seed the database and check the server log. |
| `ECONNREFUSED` or database connection errors                    | PostgreSQL is not running, or `DATABASE_URL` is wrong. Verify the host, port, user, password, and database name.                |
| `Session table not ready ... Retrying`                          | The server started before the database. It retries automatically; start the database and wait, or restart the server.           |
| `npm run seed` refuses to run                                   | Scenarios already exist. Use `npm run seed -- --reset`, or use `seed.sql`.                                                      |
| `npm run seed` fails with a missing file                        | `public/scenarios/<category>/data.json` is absent. Use `psql "$DATABASE_URL" -f seed.sql` instead.                              |
| Port 3000 is already in use                                     | Set `PORT` in `.env` (the Vite proxy follows it) or stop the other process.                                                     |
| Login succeeds but you are immediately signed out in production | `NODE_ENV=production` without HTTPS, or a proxy without `trust proxy`. Check the cookie settings and the deployment URL.        |
| `401 Not authenticated` on account or submit pages              | You are not logged in, or the session expired. Log in again.                                                                    |

---

## Known Limitations

- Only **email**, **text-message**, and **website** scenarios are implemented end to end. The other topic pages (investments, job offers, online listings, phone calls, QR codes, social media) exist in the navigation, but the API rejects unsupported types with `404`.
- There is no admin or moderation interface yet; submissions are stored with a `pending` status.
- No automated tests, no password reset, and no email verification.
- Scenario seed JSON is not committed; the SQL seed is the reliable way to populate a fresh database.
- The `.env.example` uses port `5433`, which matches a Docker-mapped PostgreSQL instance. Adjust it for your setup.

---

## Future Work

These are deliberate next steps rather than missing pieces of the current release. Each one builds on infrastructure that already exists in the project and is tracked as an issue:

1. **System-aware theme.** Follow live operating-system theme changes instead of only reading the preference on page load, and offer an explicit "System" choice alongside light and dark. ([#37](https://github.com/CC09092025/ScamScan-TW/issues/37))
2. **Username changes.** Let a signed-in user choose a new username after confirming their password. Uniqueness is enforced by the database, so the old username becomes available as soon as the row is updated. A change limit or cooldown would need to be defined. ([#38](https://github.com/CC09092025/ScamScan-TW/issues/38))
3. **Email confirmation.** Verify ownership of an email address, likely with a short code, before an account is created. ([#39](https://github.com/CC09092025/ScamScan-TW/issues/39))
4. **Email changes.** Let a user move an account to a new email address after confirming their password, with confirmation sent to the old address. The new address would most likely not need confirmation. ([#40](https://github.com/CC09092025/ScamScan-TW/issues/40))
5. **Phone number sign-in.** Optionally add a phone number as a second login method (or the primary one), with verification before it is attached to an account. ([#41](https://github.com/CC09092025/ScamScan-TW/issues/41))
6. **Reset all progress.** Clear every saved scenario result at once instead of one scenario at a time, gated by a password and optionally an email or phone confirmation. ([#42](https://github.com/CC09092025/ScamScan-TW/issues/42))
7. **Admin panel.** Give authorized staff a place to review submitted scenarios, approve, reject, or edit them, and manage accounts for moderation or support. ([#43](https://github.com/CC09092025/ScamScan-TW/issues/43))
8. **Progression locks.** Require a scenario to be completed before the next one unlocks. The exact rule (all correct selections, or success with some flags missed) still needs to be decided. ([#44](https://github.com/CC09092025/ScamScan-TW/issues/44))
9. **Learn quizzes.** Add a short quiz at the end of each Learn module so users can test the material immediately before trying the scenarios. ([#45](https://github.com/CC09092025/ScamScan-TW/issues/45))

---

## Contributing

1. Fork the repository and create a branch: `git checkout -b feature/my-change`.
2. Install dependencies: `npm install`.
3. Make your change and keep the existing style: run `npx prettier --write .` and `npx eslint .`.
4. Verify the production build: `npm run build`.
5. Open a pull request describing the change and how you tested it.

If you are adding a new scenario format, update the schema, the seeder, the API query/loader, and the frontend renderer/review modules together.

---

## Credits

- Built by **Cartert Atkins** ([@CC09092025](https://github.com/CC09092025)) as a Web Development course project.
- Icons by [Lucide](https://lucide.dev/).
- Styling with [Tailwind CSS](https://tailwindcss.com/).
- Bundling and dev server by [Vite](https://vite.dev/).
- API with [Express](https://expressjs.com/).
- Data storage with [PostgreSQL](https://www.postgresql.org/).

---

---

ScamScan is an educational project. It is intended to raise awareness of common scams, phishing attempts, and online security threats. Its content and interactive activities are for educational purposes only and are not professional cybersecurity advice or a guarantee of protection.

Scam techniques evolve constantly. ScamScan cannot guarantee that every malicious message will be identified or that its educational content will remain current.

Always verify suspicious communications independently, and never share personal or sensitive information with an untrusted source. The authors are not responsible for losses or consequences resulting from the use or misuse of the information in this project.

As a course project, ScamScan may not receive ongoing maintenance, security updates, or content revisions after the course has concluded.

---

## License

No license file is included in this repository. Unless the author grants a license, the default copyright applies: please contact the author before reusing or redistributing the code or content.
