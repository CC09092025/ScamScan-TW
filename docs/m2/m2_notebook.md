# Studio Project 1, Milestone 2: Project Notebook

> **How to use this notebook.** Replace every line that says `YOUR ANSWER HERE` (and delete the grey instruction lines that start with `>`) with your own work. Keep the headings. Commit after each part. Do not leave any instruction text in your final version. Save this file in the root of your repository as `notebook-m2.md`.

**Student name:** Carter Atkins
**GitHub username:** CC09092025
**Project name:** ScamScan
Repository is titled ScamScan-TW because it utalizes TailWind. However TW is not a part of the websites branding.

> This notebook is my own individual work. I wrote my own plan, data, code, tests and reflections.

---

## Part 0: Set Up and Adapt Your Issues

**Repository link:** https://github.com/CC09092025/ScamScan-TW

```text
~/Projects/ScamScan-TW main* ⇡
❯ git log --oneline | wc -l
61

~/Projects/ScamScan-TW main* ⇡
❯ git tag
v0.1.0
```

### 0.3 Live Server

- **The address bar of my page when opened with Live Server:** http://localhost:5173/ (Server Creating Using `npm run dev`)

### 0.4 My three features

> Each of your Issues #3, #4 and #5 becomes one browser-only feature: **Show** (load and display a list from `data.json`), **Find** (live search), **Add** (validated form, then mark and tally). Edit each issue on GitHub with a new, specific title. The "Done when" checklist comes at the end of Part 1.

| Issue | Feature title (as edited on GitHub) | Kind (Show, Find or Add) | Success criterion from Milestone 1 it serves                                                                       |
| ----- | ----------------------------------- | ------------------------ | ------------------------------------------------------------------------------------------------------------------ |
| #3    | Display Available Email Scenarios   | Show                     | Users can complete the available scenarios without assistance and receive immediate feedback.                      |
| #4    | Search and Filter Email Scenarios   | Find                     | Users can correctly identify at least 80% of suspicious elements in the scenarios presented.                       |
| #5    | Add New Email Scenarios             | Add                      | Users can complete the available scenarios and practise distinguishing between legitimate and fraudulent messages. |

**Did any of my Milestone 1 Must-haves need a server (log in, save forever, send email)? What did I do with it?**

No. None of my Milestone 1 Must-haves required a server. Although I included user accounts and persistent progress tracking in my initial data sketch, these were explicitly marked as Won't-have features for V1. I kept the first version browser-only, focusing on learning modules, email scenarios, and immediate feedback without requiring user registration or a backend.

---

## Part 1: Plan the Behaviour

### 1.1 Show spec

| Question                                          | My answer                                                                                                                         |
| ------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| Which pages show data, and which part of the page | Home page: featured scenario cards in the main content area. Play page: available email scenarios in the scenario selection area. |
| Fields of each card, in wireframe order           | Scenario title, description, category, and difficulty.                                                                            |
| Loading message (exact text)                      | Loading scenarios...                                                                                                              |
| Message if the file cannot be loaded (exact text) | Unable to load scenarios. Please try again later.                                                                                 |
| Empty-list message (exact text)                   | No scenarios available.                                                                                                           |
| How many cards the home page shows                | 3 cards.                                                                                                                          |

### 1.2 Find spec

| Question                                                       | My answer                                                                                                           |
| -------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| Fields the search looks at (at least two)                      | Scenario title, description, and category.                                                                          |
| What must NOT matter (capitals, extra spaces)                  | Capitalization and leading, trailing, or repeated spaces should not affect search results.                          |
| Count line, in my own words (pattern with numbers)             | Showing X of Y scenarios.                                                                                           |
| No-match message (exact text)                                  | No scenarios match your search.                                                                                     |
| When the filter runs (events, and once after the data arrives) | Whenever the user types, changes or clears the search field, and once after the scenario data has finished loading. |

### 1.3 Add spec

> List the fields in the same order as the form. Validate in this order and stop at the first problem. Write the exact message now, and use it exactly in the code.

| #   | Field          | Control type    | Rule                                     | Exact message                        |
| --- | -------------- | --------------- | ---------------------------------------- | ------------------------------------ |
| 1   | Scenario title | Text input      | Required; cannot be empty or whitespace. | Please enter a scenario title.       |
| 2   | Description    | Textarea        | Required; cannot be empty or whitespace. | Please enter a scenario description. |
| 3   | Category       | Select dropdown | A category must be selected.             | Please select a scenario category.   |
| 4   | Difficulty     | Select dropdown | A difficulty level must be selected.     | Please select a difficulty level.    |

- **What a good add does (list every change on the page):** Adds the new scenario to the displayed list, updates the total scenario count, displays a success message, and clears the form fields.
- **The mark state (what the true/false field means, and the words for each state):** The completed boolean indicates whether a scenario has been completed. true displays Completed, while false displays Not completed.
- **Tally line (pattern):** X of Y scenarios completed.

### 1.4 Test plan

> At least five tests per feature, written BEFORE the code. Keep the same numbering when you run them in Part 6.

| ID  | Feature | Do this                                                            | You should see                                                                                                       |
| --- | ------- | ------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------- |
| S1  | Show    | Open the page containing the scenario list.                        | All scenarios from `data.json` are displayed as cards.                                                               |
| S2  | Show    | Check the information displayed on a scenario card.                | Each card displays its title, description, category, and difficulty.                                                 |
| S3  | Show    | Wait for the scenario data to finish loading.                      | The loading message disappears and the scenario cards appear.                                                        |
| S4  | Show    | Temporarily make `data.json` unavailable and reload the page.      | The message "Unable to load scenarios. Please try again later." appears.                                             |
| S5  | Show    | Load a valid JSON file containing an empty scenario list.          | The message "No scenarios available." appears.                                                                       |
| F1  | Find    | Search for a word appearing in a scenario title.                   | Only scenarios matching the search are displayed.                                                                    |
| F2  | Find    | Search using different capitalization than the scenario title.     | Matching scenarios are still displayed.                                                                              |
| F3  | Find    | Search using leading or trailing spaces.                           | Matching scenarios are still displayed.                                                                              |
| F4  | Find    | Search for a word appearing in a scenario description or category. | Scenarios matching those fields are displayed.                                                                       |
| F5  | Find    | Search for a word that does not appear in any scenario.            | The message "No scenarios match your search." appears.                                                               |
| A1  | Add     | Submit the form with all four fields completed correctly.          | The new scenario appears in the list, the total count increases, a success message appears, and the form is cleared. |
| A2  | Add     | Submit the form with an empty scenario title.                      | The message "Please enter a scenario title." appears and the scenario is not added.                                  |
| A3  | Add     | Submit the form with an empty description.                         | The message "Please enter a scenario description." appears and the scenario is not added.                            |
| A4  | Add     | Submit the form without selecting a category.                      | The message "Please select a scenario category." appears and the scenario is not added.                              |
| A5  | Add     | Submit the form without selecting a difficulty level.              | The message "Please select a difficulty level." appears and the scenario is not added.                               |

### 1.5 "Done when" checklists

> Three checks for each issue, copied from your test plan. Paste what you wrote on GitHub.

| Issue | "Done when" (three checks, with test ids)                                                                                                                                                                                 |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| #3    | - [ ] S1: All scenarios from `data.json` are displayed as cards.<br>- [ ] S2: Each card displays its title, description, category, and difficulty.<br>- [ ] S4: An error message appears if `data.json` cannot be loaded. |
| #4    | - [ ] F1: Searching by scenario title returns matching results.<br>- [ ] F2: Searching ignores capitalization.<br>- [ ] F5: A message appears when no scenarios match the search.                                         |
| #5    | - [ ] A1: A valid scenario can be added successfully.<br>- [ ] A2: An empty title is rejected with an error message.<br>- [ ] A3: An empty description is rejected with an error message.                                 |

---

## Part 2: The Data File

### 2.2 My data.json

> Paste the whole file. 8 to 12 items. Note which item has the tricky text and which has the long text.

```json
YOUR ANSWER HERE
```

- **Fields, and what each one holds (one line each):** YOUR ANSWER HERE
- **Which M1 data detail each field comes from:** YOUR ANSWER HERE
- **Tricky-text item (id) and long-text item (id):** YOUR ANSWER HERE
- **Which of my Milestone 1 form controls are NOT fields of an item, and why:** YOUR ANSWER HERE

### 2.3 Console proof

```text
(JSON.parse('[{"id": 1,}]')   the exact error message)
```

```text
(JSON.parse('[{"id": 1}]')   the result)
```

**What is wrong with `[{"id": 1,}]`, and why would the same mistake in `data.json` break the page?** YOUR ANSWER HERE

### 2.4 Network panel proof

- **Request method:** YOUR ANSWER HERE
- **Status code:** YOUR ANSWER HERE
- **Content-Type:** YOUR ANSWER HERE
- **Size and time:** YOUR ANSWER HERE

---

## Part 3: Show It (fetch and render)

### 3.1 My code

```js
YOUR ANSWER HERE
```

### 3.2 Home page code

```js
YOUR ANSWER HERE
```

### 3.3 Live Server or file://

- **The Console message when I opened the core page by double-clicking it (file://):** YOUR ANSWER HERE

### 3.4 Console proof

```text
(document.querySelectorAll("#item-list article").length)
```

```text
(the message I see when the path is wrong, for example "dta.json")
```

```text
(the message I see when data.json has a trailing comma)
```

```text
(the message I see when data.json is []  )
```

### 3.5 Breakpoint

- **Where I put the breakpoint (file and line):** YOUR ANSWER HERE
- **One sentence on what I saw in the Scope panel and what it told me:** YOUR ANSWER HERE

### 3.6 Explain

- **Why does `fetch()` not reject on a 404, and what do I check instead?** YOUR ANSWER HERE
- **Why are there two `await` lines (fetch and `.json()`)?** YOUR ANSWER HERE
- **What did I see on Slow 3G, and why did the page not freeze?** YOUR ANSWER HERE

```text
(git log v0.1.0..HEAD --oneline | wc -l   after the merge of feature/show-items: expect about 12)
```

---

## Part 4: Find It (live filter)

### 4.1 My code

```js
YOUR ANSWER HERE
```

### 4.2 Console proof

```text
(document.querySelector("#result-count").textContent   on load, after one search, after a nonsense search)
```

```text
(document.querySelector("#no-results").classList.contains("hidden")   for the same three moments)
```

### 4.3 Explain

- **Why does an empty search box show every item?** YOUR ANSWER HERE
- **Why do I filter the `items` array and not the cards on the page?** YOUR ANSWER HERE
- **Why is `filterItems` called again inside `loadItems`?** YOUR ANSWER HERE

```text
(git log v0.1.0..HEAD --oneline | wc -l   after the merge of feature/find-items: expect about 18)
```

### 4.4 Pace check

```text
(git log v0.1.0..HEAD --format='%ad' --date=short | sort -u | wc -l   halfway: you need at least two days now)
```

---

## Part 5: Add It (validated form, mark and tally)

### 5.1 My code

```js
YOUR ANSWER HERE
```

### 5.2 Console proof

```text
(document.querySelector("#form-message").textContent   after each refused input in tests A1 to A4)
```

```text
(document.querySelector("#item-list").textContent.trim()   after my own good add, and after the <b>Ana</b> add)
```

```text
(document.querySelector("#tally").textContent   after load, after one mark, after one unmark)
```

### 5.3 Explain

- **Why do I listen for `submit` on the form and not `click` on the button?** YOUR ANSWER HERE
- **Why does `Number("")` need a check before `Number.isInteger()`?** YOUR ANSWER HERE
- **Why must the mark state live in the `items` array and not only in a CSS class?** YOUR ANSWER HERE

```text
(git log v0.1.0..HEAD --oneline | wc -l   after the merge of feature/add-items: expect about 26)
```

---

## Part 6: Test, Break and Debug

### 6.1 Test results

> Run every test from your plan (1.4). Mark Pass or Fail. A failure that you found and fixed is a good sign.

| ID  | Pass or fail | If fail: what was wrong, and the commit that fixed it |
| --- | ------------ | ----------------------------------------------------- |
| S1  |              |                                                       |
| S2  |              |                                                       |
| S3  |              |                                                       |
| S4  |              |                                                       |
| S5  |              |                                                       |
| F1  |              |                                                       |
| F2  |              |                                                       |
| F3  |              |                                                       |
| F4  |              |                                                       |
| F5  |              |                                                       |
| A1  |              |                                                       |
| A2  |              |                                                       |
| A3  |              |                                                       |
| A4  |              |                                                       |
| A5  |              |                                                       |

### 6.2 Break it on purpose

| Break                                                 | What I predicted | Exact Console message (or what I saw) | Cause | Fix |
| ----------------------------------------------------- | ---------------- | ------------------------------------- | ----- | --- |
| (a) Wrong id in a `querySelector`                     |                  |                                       |       |     |
| (b) No `await` before `response.json()`               |                  |                                       |       |     |
| (c) No `event.preventDefault()` in the submit handler |                  |                                       |       |     |
| (d) No `return` after a refusal message               |                  |                                       |       |     |

### 6.3 Two requests compared

- **The `data.json` row, status and size, when the file is there:** YOUR ANSWER HERE
- **The same row when the file is renamed:** YOUR ANSWER HERE
- **What changed in the response, and why my code had to check `response.ok`:** YOUR ANSWER HERE

### 6.4 Bug log

> At least one real bug that you did not plan, found while testing. Write "none" only if you truly found none, and say how you looked.

| #   | What I saw | Where I found it (file and line) | Cause | Fix |
| --- | ---------- | -------------------------------- | ----- | --- |
| 1   |            |                                  |       |     |

### 6.5 My Milestone 1 success criteria, re-checked

| Success criterion (copy from Milestone 1) | Met? | Evidence (a number, a time, a Console line) |
| ----------------------------------------- | ---- | ------------------------------------------- |
| 1.                                        |      |                                             |
| 2.                                        |      |                                             |
| 3.                                        |      |                                             |

### 6.6 Screen sizes

- **375px (no sideways page scroll, text and buttons readable):** YOUR ANSWER HERE
- **800px:** YOUR ANSWER HERE
- **1280px:** YOUR ANSWER HERE

---

## Part 7: Polish

### 7.1 Checks

- [ ] `#list-status`, `#latest-status`, `#result-count`, `#no-results` and `#tally` have `aria-live="polite"`, and `#form-message` has `role="alert"`
- [ ] Both pages have a `<noscript>` message, and I saw it with JavaScript turned off
- [ ] `.hidden`, `.message` and `.done` work, and use colours from `:root`
- [ ] No red messages in the Console during normal use
- [ ] No `localStorage`, no cookies, and no data from any address except my own `data.json`
- [ ] No sideways page scroll at 375px

### 7.2 Contrast re-check

| Text colour | On  | What it is                   | Ratio | Passes? |
| ----------- | --- | ---------------------------- | ----- | ------- |
|             |     | Error message on the page    |       |         |
|             |     | Error message on a card      |       |         |
|             |     | Text of a marked (done) card |       |         |
|             |     |                              |       |         |

### 7.3 Code scan

```text
(the grep commands from step 7.3 of the guide: each one should print nothing)
```

### 7.4 Validators and screenshots

- **Home page (HTML):** screenshot `screenshots/m2/home-validation.png`
- **Core page (HTML):** screenshot `screenshots/m2/core-validation.png`
- **What the W3C CSS Validator said (and whether any warning matters):** YOUR ANSWER HERE

> Embed your screenshots: `screenshots/m2/home-1280.png`, `screenshots/m2/core-375.png`, `screenshots/m2/core-1280.png`, and `screenshots/m2/core-error-375.png` (a form error on show).

YOUR ANSWER HERE

---

## Part 8: Git and GitHub

**Repository:** https://github.com/...
**Issue #3 (closed):** https://github.com/...
**Issue #4 (closed):** https://github.com/...
**Issue #5 (closed):** https://github.com/...
**Merged Pull Request, Show:** https://github.com/...
**Merged Pull Request, Find:** https://github.com/...
**Merged Pull Request, Add:** https://github.com/...
**Merged Pull Request, Polish:** https://github.com/...
**Three open issues for the server milestone:** https://github.com/... , https://github.com/... , https://github.com/...
**Release v0.2.0:** https://github.com/...

```text
(git log v0.1.0..HEAD --oneline | wc -l)
```

```text
(git log v0.1.0..HEAD --format='%ad' --date=short | sort -u | wc -l)
```

```text
(git tag)
```

```text
(git branch -a)
```

```text
(git log --oneline --graph --all | head -25)
```

---

## Part 9: Reflection

> Two to four sentences each, about your own project.

1. **Async:** YOUR ANSWER HERE
2. **Data and page:** YOUR ANSWER HERE
3. **Validation:** YOUR ANSWER HERE
4. **The hardest bug:** YOUR ANSWER HERE
5. **Plan against result:** YOUR ANSWER HERE
6. **Next milestone (what changes when `data.json` becomes a server address):** YOUR ANSWER HERE
7. **Tools (including any AI tool, and what I did myself):** YOUR ANSWER HERE

### Self-assessment

| Area                                | Points | My score | One line of justification |
| ----------------------------------- | ------ | -------- | ------------------------- |
| Behaviour plan and data file        | 10     |          |                           |
| Show: fetch and render              | 20     |          |                           |
| Find: live filter                   | 15     |          |                           |
| Add: validated form, mark and tally | 20     |          |                           |
| Testing and debugging               | 10     |          |                           |
| Quality and accessibility           | 5      |          |                           |
| Git and GitHub                      | 15     |          |                           |
| Reflection and completeness         | 5      |          |                           |

## Bonus (optional)

- **Level up (+3):** which one, the code, and a Console proof: YOUR ANSWER HERE
- **Live site (+2):** https://...
