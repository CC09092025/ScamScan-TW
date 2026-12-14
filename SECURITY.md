# Security Policy

## Supported Versions

ScamScan is deployed from the `main` branch and does not currently publish versioned releases. Security fixes are applied to the latest commit on `main`.

| Version             | Supported          |
| ------------------- | ------------------ |
| `main` (latest)     | :white_check_mark: |
| Older commits/forks | :x:                |

If you deploy your own fork, you are responsible for keeping it up to date with upstream fixes.

## Reporting a Vulnerability

Please **do not open a public issue** for a security problem.

**Preferred:** use GitHub's private vulnerability reporting on this repository:

<https://github.com/CC09092025/ScamScan-TW/security/advisories/new>

You can also reach it from the repository's **Security** tab → **Report a vulnerability**.

If you cannot use GitHub, contact the maintainer, [@CC09092025](https://github.com/CC09092025), through their GitHub profile. If you must open a public issue to ask for a private contact method, do not include any vulnerability details.

### What to include

- A description of the issue and its potential impact
- Steps to reproduce, or a proof of concept
- The affected page, endpoint, commit, or URL
- Any environment details needed to reproduce it
- A suggested fix, if you have one
- Whether you want public credit

### What to expect

- Acknowledgement of the report: within **7 days**
- Initial assessment (accepted / needs more information / declined): within **14 days**
- Status updates while it is open: at least every **14 days**
- If accepted: a fix on `main`, coordinated disclosure, and credit unless you prefer to stay anonymous
- If declined: a short explanation (out of scope, not reproducible, expected behaviour, etc.)

This is a course project with limited maintenance, so these are best-effort targets rather than guaranteed service levels. Please give us a reasonable chance to fix the issue before disclosing it publicly.

## Scope

**In scope:**

- Authentication, sessions, and account authorization
- Access to another account's submissions or saved results
- SQL injection, cross-site scripting (XSS), cross-site request forgery (CSRF), and open redirects
- Server-side input validation and file or path handling
- Secrets or personal data exposed by the application or repository

**Out of scope:**

- The accuracy or educational quality of scam content
- Vulnerabilities in third-party dependencies that are already reported upstream
- Denial of service through unrealistic traffic volume
- Self-XSS, or issues that require a user to paste code into their own console
- Social engineering of the maintainer or of ScamScan users
- Automated-scanner output without a concrete, reproducible impact
- Features that are explicitly documented as not implemented yet (for example, email verification or an admin panel)

## Testing Guidelines

- Use your own account and test data.
- Do not access, modify, or delete another user's data.
- Do not run automated scans or load tests against the live deployment.
- ScamScan stores no payment information; treat any real personal data you encounter as off-limits.

## Safe Harbor

We will not pursue legal action for good-faith security research that follows this policy. We ask that you:

- Avoid privacy violations, data destruction, and service disruption
- Stop testing once you have confirmed a vulnerability
- Report it privately and give us time to respond

Thank you for helping keep ScamScan and its users safe.
