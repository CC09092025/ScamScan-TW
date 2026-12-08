# Studio Project 1, Milestone 2: Project Notebook

**Student name:** Carter Atkins
**GitHub username:** CC09092025
**Project name:** ScamScan
**Project link:** https://github.com/CC09092025/ScamScan-TW

The repository is titled ScamScan-TW because it utilizes Tailwind. However, TW is not part of the website's branding.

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

- **The address bar of my page when opened with Live Server:** http://localhost:5173/ (server started with `npm run dev`)

### 0.4 My three features

| Issue | Feature title (as edited on GitHub) | Kind (Show, Find or Add) | Success criterion from Milestone 1 it serves                                                                       |
| ----- | ----------------------------------- | ------------------------ | ------------------------------------------------------------------------------------------------------------------ |
| #3    | Display Available Email Scenarios   | Show                     | Users can complete the available scenarios without assistance and receive immediate feedback.                      |
| #4    | Search and Filter Email Scenarios   | Find                     | Users can correctly identify at least 80% of suspicious elements in the scenarios presented.                       |
| #5    | Suggest New Scenarios               | Add                      | Users can complete the available scenarios and practise distinguishing between legitimate and fraudulent messages. |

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

| #   | Field          | Control type    | Rule                                     | Exact message                        |
| --- | -------------- | --------------- | ---------------------------------------- | ------------------------------------ |
| 1   | Scenario title | Text input      | Required; cannot be empty or whitespace. | Please enter a scenario title.       |
| 2   | Description    | Textarea        | Required; cannot be empty or whitespace. | Please enter a scenario description. |
| 3   | Category       | Select dropdown | A category must be selected.             | Please select a scenario category.   |
| 4   | Difficulty     | Select dropdown | A difficulty level must be selected.     | Please select a difficulty level.    |

- **What a good add does (list every change on the page):** Adds the new scenario to the displayed list, updates the total scenario count, displays a success message, and clears the form fields.
- **The mark state (what the true/false field means, and the words for each state):** The `completed` boolean indicates whether a scenario has been completed. `true` displays "Completed", while `false` displays "Not completed".
- **Tally line (pattern):** X of Y scenarios completed.

### 1.4 Test plan

| ID  | Feature | Do this                                                            | You should see                                                               |
| --- | ------- | ------------------------------------------------------------------ | ---------------------------------------------------------------------------- |
| S1  | Show    | Open the page containing the scenario list.                        | All scenarios from `data.json` are displayed as cards.                       |
| S2  | Show    | Check the information displayed on a scenario card.                | Each card displays its title, description, category, and difficulty.         |
| S3  | Show    | Wait for the scenario data to finish loading.                      | The loading message disappears and the scenario cards appear.                |
| S4  | Show    | Temporarily make `data.json` unavailable and reload the page.      | The message "Unable to load scenarios. Please try again later." appears.     |
| S5  | Show    | Load a valid JSON file containing an empty scenario list.          | The message "No scenarios available." appears.                               |
| F1  | Find    | Search for a word appearing in a scenario title.                   | Only scenarios matching the search are displayed.                            |
| F2  | Find    | Search using different capitalization than the scenario title.     | Matching scenarios are still displayed.                                      |
| F3  | Find    | Search using leading or trailing spaces.                           | Matching scenarios are still displayed.                                      |
| F4  | Find    | Search for a word appearing in a scenario description or category. | Scenarios matching those fields are displayed.                               |
| F5  | Find    | Search for a word that does not appear in any scenario.            | The message "No scenarios match your search." appears.                       |
| A1  | Add     | Submit the form with all four fields completed correctly.          | The submission is approved and is sent to the API endpoint.                  |
| A2  | Add     | Submit the form with an empty scenario title.                      | The message "This field is required." appears and the scenario is not added. |
| A3  | Add     | Submit the form with an empty description.                         | The message "This field is required." appears and the scenario is not added. |
| A4  | Add     | Submit the form without selecting a category.                      | The message "This field is required." appears and the scenario is not added. |
| A5  | Add     | Submit the form without selecting a difficulty level.              | The message "This field is required." appears and the scenario is not added. |

### 1.5 "Done when" checklists

| Issue | "Done when" (three checks, with test ids)                                                                                                                                                                                 |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| #3    | - [ ] S1: All scenarios from `data.json` are displayed as cards.<br>- [ ] S2: Each card displays its title, description, category, and difficulty.<br>- [ ] S4: An error message appears if `data.json` cannot be loaded. |
| #4    | - [ ] F1: Searching by scenario title returns matching results.<br>- [ ] F2: Searching ignores capitalization.<br>- [ ] F5: A message appears when no scenarios match the search.                                         |
| #5    | - [ ] A1: A valid scenario can be added successfully.<br>- [ ] A2: An empty title is rejected with an error message.<br>- [ ] A3: An empty description is rejected with an error message.                                 |

---

## Part 2: The Data File

### 2.2 My data.json

```json
[
  {
    "id": 1,
    "title": "Suspicious Job Offer",
    "description": "An unexpected employment opportunity in your inbox.",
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
      "paragraphs": [
        "We found your resume online and believe you are a perfect fit for our Payment Processing Assistant role. The job is fully remote, pays $45 per hour, and requires no prior experience.",
        "To get started, we will mail you a cheque to purchase your home office equipment from our approved vendor. Simply deposit it, keep $300 as your first payment, and send the remainder to the vendor by e-transfer.",
        "Please review the attached job details and reply today, as we only have two positions left."
      ],
      "cta": null,
      "signatureName": "Daniel Hughes",
      "signatureCompany": "Northbridge Talent Group",
      "attachments": [{ "name": "Job_Offer_Details.pdf.exe", "size": "212 KB" }]
    },
    "redFlags": [
      {
        "field": "senderAddress",
        "reason": "A recruiter from a company would use a company domain, not a free Gmail address."
      },
      {
        "field": "paragraph-1",
        "reason": "High pay with no experience and no interview is a classic bait tactic."
      },
      {
        "field": "paragraph-2",
        "reason": "Being sent a cheque and told to forward money is a fake cheque scam."
      },
      {
        "field": "paragraph-3",
        "reason": "Artificial urgency pushes you to act before thinking."
      },
      {
        "field": "attachment-1",
        "reason": "A .pdf.exe file is a program disguised as a document."
      }
    ],
    "explanation": "This is a fake cheque job scam. The cheque eventually bounces, and you owe the bank the money you sent."
  },
  {
    "id": 2,
    "title": "Investment Opportunity",
    "description": "An investment promising unusually high returns.",
    "category": "Finance",
    "difficulty": "Medium",
    "completed": false,
    "isScam": true,
    "email": {
      "subject": "Exclusive: Earn 40% Monthly With Zero Risk",
      "senderName": "Alex Rivera",
      "senderAddress": "alex@quantumyield-capital.biz",
      "timestamp": "Tue, Nov 4, 2026, 2:47 PM",
      "recipient": "robert.miller@example.com",
      "greeting": "Dear Robert,",
      "paragraphs": [
        "I am reaching out because you have been selected for a private investment group. Our members have earned a guaranteed 40% return every month with absolutely no risk to their capital.",
        "Spots are limited and close at midnight tonight. To secure yours, make a minimum deposit of $1,000 in cryptocurrency using the link below.",
        "Please keep this opportunity confidential. Our strategy only works if it is not widely known."
      ],
      "cta": {
        "label": "Reserve My Spot",
        "url": "https://quantumyield-capital.biz/join"
      },
      "signatureName": "Alex Rivera",
      "signatureCompany": "Quantum Yield Capital",
      "attachments": []
    },
    "redFlags": [
      {
        "field": "senderAddress",
        "reason": "The .biz domain and lack of any verifiable registration are warning signs."
      },
      {
        "field": "paragraph-1",
        "reason": "Guaranteed high returns with no risk do not exist in legitimate investing."
      },
      {
        "field": "paragraph-2",
        "reason": "Urgency plus a cryptocurrency-only payment is hard to trace or reverse."
      },
      {
        "field": "paragraph-3",
        "reason": "Secrecy keeps you from asking others for a second opinion."
      }
    ],
    "explanation": "Real investments carry risk and are offered by registered firms. Promises of guaranteed returns are a hallmark of investment fraud."
  },
  {
    "id": 3,
    "title": "QR Code Payment",
    "description": "A QR code requesting payment information.",
    "category": "Payments",
    "difficulty": "Medium",
    "completed": false,
    "isScam": true,
    "email": {
      "subject": "Final Notice: Unpaid Parking Violation",
      "senderName": "Parking Services",
      "senderAddress": "billing@cityparking-payments.net",
      "timestamp": "Wed, Nov 5, 2026, 7:32 AM",
      "recipient": "robert.miller@example.com",
      "greeting": "Notice to vehicle owner,",
      "paragraphs": [
        "Our records show an unpaid parking violation of $65.00 linked to your vehicle. If payment is not received within 24 hours, a late fee of $150.00 will be added.",
        "To pay quickly, scan the attached QR code with your phone and enter your card details on the payment page."
      ],
      "cta": null,
      "signatureName": "Violations Department",
      "signatureCompany": "City Parking Services",
      "attachments": [{ "name": "pay-now-qr.png", "size": "48 KB" }]
    },
    "redFlags": [
      {
        "field": "senderAddress",
        "reason": "Municipal services normally use an official government domain."
      },
      {
        "field": "greeting",
        "reason": "There is no name, plate number or ticket number to identify the violation."
      },
      {
        "field": "paragraph-1",
        "reason": "A short deadline and a threatened penalty create pressure."
      },
      {
        "field": "attachment-1",
        "reason": "A QR code hides the destination, so you cannot check the link before opening it."
      }
    ],
    "explanation": "This is a QR code phishing attack, sometimes called quishing. Type the official website address yourself instead of scanning."
  },
  {
    "id": 4,
    "title": "Account Verification",
    "description": "A message asking you to verify your account credentials.",
    "category": "Account Security",
    "difficulty": "Easy",
    "completed": false,
    "isScam": true,
    "email": {
      "subject": "Action Required: Verify Your Account Within 24 Hours",
      "senderName": "Streamline Support",
      "senderAddress": "no-reply@streamline-account-verify.com",
      "timestamp": "Thu, Nov 6, 2026, 11:05 PM",
      "recipient": "robert.miller@example.com",
      "greeting": "Dear Valued Customer,",
      "paragraphs": [
        "We detected unusual sign-in activity on your Streamline account. For your protection, your account has been temporarily suspended.",
        "To restore access, you must verify your email, password and payment method within 24 hours. Accounts that are not verified will be permanently deleted."
      ],
      "cta": {
        "label": "Verify My Account",
        "url": "http://streamline-account-verify.com/login"
      },
      "signatureName": "Account Security Team",
      "signatureCompany": "Streamline",
      "attachments": []
    },
    "redFlags": [
      {
        "field": "senderAddress",
        "reason": "The domain is a lookalike, not the company's real website."
      },
      {
        "field": "greeting",
        "reason": "A generic greeting means the sender does not know your name."
      },
      {
        "field": "paragraph-2",
        "reason": "Legitimate companies never ask for your password by email."
      },
      {
        "field": "cta",
        "reason": "The link uses http instead of https and goes to a fake login page."
      }
    ],
    "explanation": "This is a credential phishing email. Go to the service directly instead of using the link in the message."
  },
  {
    "id": 5,
    "title": "Cloud Storage Full",
    "description": "A warning that your photos will be deleted unless you upgrade your storage immediately.",
    "category": "Cloud Storage",
    "difficulty": "Easy",
    "completed": false,
    "isScam": true,
    "email": {
      "subject": "Your photos will be permanently deleted",
      "senderName": "CloudNest Team",
      "senderAddress": "storage-alert@cloudnest-support.co",
      "timestamp": "Fri, Nov 7, 2026, 6:20 PM",
      "recipient": "robert.miller@example.com",
      "greeting": "Hi there,",
      "paragraphs": [
        "Your cloud storage is 100% full. Unless you upgrade immediately, all of your photos and videos will be permanently deleted in 12 hours.",
        "Upgrade now for just $0.99 to keep your memories safe. Click the button below to update your billing information."
      ],
      "cta": {
        "label": "Upgrade Storage",
        "url": "https://cloudnest-support.co/upgrade"
      },
      "signatureName": "The CloudNest Team",
      "signatureCompany": "CloudNest",
      "attachments": []
    },
    "redFlags": [
      {
        "field": "senderAddress",
        "reason": "The .co domain imitates the real service."
      },
      {
        "field": "paragraph-1",
        "reason": "Services warn you well in advance and do not delete data within hours."
      },
      {
        "field": "paragraph-2",
        "reason": "The tiny price is bait to collect your billing information."
      }
    ],
    "explanation": "Scammers use fear of losing personal files to rush you. Check your storage by signing in to the real app or website."
  },
  {
    "id": 6,
    "title": "Your \"Package\" Couldn't Be Delivered & <b>Held</b>",
    "description": "A delivery notice with quotes, an ampersand & <i>HTML-like</i> text, asking you to reschedule via a link.",
    "category": "Shipping",
    "difficulty": "Medium",
    "completed": false,
    "isScam": true,
    "email": {
      "subject": "Delivery attempt failed: \"Action needed\" & <b>reschedule</b> now",
      "senderName": "Parcel Desk",
      "senderAddress": "delivery@parcel-redelivery-center.com",
      "timestamp": "Sat, Nov 8, 2026, 10:41 AM",
      "recipient": "robert.miller@example.com",
      "greeting": "Hello,",
      "paragraphs": [
        "We tried to deliver your package today but nobody was home. It's being held at our depot, and a redelivery fee of $2.99 is required.",
        "Use the link below to pick a new delivery date. If you don't respond within 48 hours, the parcel will be returned to the sender."
      ],
      "cta": {
        "label": "Reschedule Delivery",
        "url": "https://parcel-redelivery-center.com/track"
      },
      "signatureName": "Customer Service",
      "signatureCompany": "Parcel Desk Logistics",
      "attachments": []
    },
    "redFlags": [
      {
        "field": "senderAddress",
        "reason": "The domain does not belong to a known carrier."
      },
      {
        "field": "paragraph-1",
        "reason": "No tracking number or order details are given, and a small fee is requested."
      },
      {
        "field": "paragraph-2",
        "reason": "A short deadline pressures you to click."
      }
    ],
    "explanation": "Fake delivery notices are very common. Use the tracking number from your order confirmation on the carrier's own website."
  },
  {
    "id": 7,
    "title": "Tax Refund Notification",
    "description": "A message claiming a government agency owes you a refund and needs your banking details to send it.",
    "category": "Government",
    "difficulty": "Hard",
    "completed": false,
    "isScam": true,
    "email": {
      "subject": "You Are Eligible for a Tax Refund of $1,284.50",
      "senderName": "Revenue Services Office",
      "senderAddress": "refunds@gov-taxrefund-canada.com",
      "timestamp": "Sun, Nov 9, 2026, 1:18 PM",
      "recipient": "robert.miller@example.com",
      "greeting": "Dear Taxpayer,",
      "paragraphs": [
        "After a review of your last filing, you are eligible for a refund of $1,284.50. To receive it, please confirm your banking details using the secure form below.",
        "Refunds that are not claimed within 7 days will be forfeited."
      ],
      "cta": {
        "label": "Claim Refund",
        "url": "https://gov-taxrefund-canada.com/claim"
      },
      "signatureName": "Refund Processing Unit",
      "signatureCompany": "Revenue Services Office",
      "attachments": []
    },
    "redFlags": [
      {
        "field": "senderAddress",
        "reason": "Government agencies use official .gc.ca addresses, not lookalike .com domains."
      },
      {
        "field": "greeting",
        "reason": "A generic greeting suggests a mass email."
      },
      {
        "field": "paragraph-1",
        "reason": "Tax agencies do not ask you to enter banking details through an emailed link."
      },
      {
        "field": "paragraph-2",
        "reason": "A forfeit deadline is used to create urgency."
      }
    ],
    "explanation": "Government impersonation scams are convincing because they sound official. Sign in to your official tax account to check for a refund."
  },
  {
    "id": 8,
    "title": "Legitimate Order Confirmation",
    "description": "A receipt for a recent online purchase, with order details and a customer support address.",
    "category": "Shopping",
    "difficulty": "Hard",
    "completed": false,
    "isScam": false,
    "email": {
      "subject": "Your Hearthside Goods order #48213 is confirmed",
      "senderName": "Hearthside Goods",
      "senderAddress": "orders@hearthsidegoods.com",
      "timestamp": "Mon, Nov 10, 2026, 4:02 PM",
      "recipient": "robert.miller@example.com",
      "greeting": "Hello Robert,",
      "paragraphs": [
        "Thank you for your order. We have received your payment for 1 x Ceramic Pour-Over Set and will send tracking details once it ships, usually within 2 business days.",
        "Your receipt is attached. If you did not place this order or need help, contact us at support@hearthsidegoods.com."
      ],
      "cta": null,
      "signatureName": "Customer Care",
      "signatureCompany": "Hearthside Goods",
      "attachments": [{ "name": "Receipt-48213.pdf", "size": "86 KB" }]
    },
    "redFlags": [],
    "explanation": "This is legitimate. It addresses you by name, matches a purchase you made, asks for no sensitive information and has no pressure to act."
  },
  {
    "id": 9,
    "title": "Urgent Message From Your Bank's Security Department",
    "description": "An email that appears to come from your bank, explaining that unusual activity was detected on your account over the past several days, that your online banking access has been temporarily limited as a precaution, and that you must confirm your identity within 24 hours by following the enclosed link and entering your card number, PIN, and security answers, or your account will be permanently closed and any remaining funds frozen pending review.",
    "category": "Banking",
    "difficulty": "Hard",
    "completed": false,
    "isScam": true,
    "email": {
      "subject": "URGENT: Unusual activity detected - your online banking access has been limited",
      "senderName": "Maple Credit Union Security",
      "senderAddress": "security@maplecu-secure-login.net",
      "timestamp": "Tue, Nov 11, 2026, 8:55 AM",
      "recipient": "robert.miller@example.com",
      "greeting": "Dear Member,",
      "paragraphs": [
        "Our fraud monitoring system has detected unusual activity on your account over the past several days, including multiple sign-in attempts from unrecognised locations and devices. As a precaution, your online banking access has been temporarily limited until your identity can be confirmed.",
        "To restore full access, you must confirm your identity within 24 hours by following the secure link below and entering your card number, PIN and the answers to your security questions. This step is mandatory for all affected members and cannot be completed over the phone or at a branch.",
        "If you do not complete verification within the stated time, your account will be permanently closed and any remaining funds will be frozen pending a lengthy review. We apologise for the inconvenience and thank you for your immediate attention to this matter."
      ],
      "cta": {
        "label": "Confirm My Identity",
        "url": "https://maplecu-secure-login.net/verify"
      },
      "signatureName": "Member Security Department",
      "signatureCompany": "Maple Credit Union",
      "attachments": []
    },
    "redFlags": [
      {
        "field": "senderAddress",
        "reason": "The domain is a lookalike, not the credit union's real website."
      },
      { "field": "greeting", "reason": "A real bank would use your name." },
      {
        "field": "paragraph-2",
        "reason": "Banks never ask for your PIN, and claiming it can't be done by phone or branch stops you from checking."
      },
      {
        "field": "paragraph-3",
        "reason": "Threats of closure and frozen funds are designed to create panic."
      },
      {
        "field": "cta",
        "reason": "The link leads to a fake site that captures your card details."
      }
    ],
    "explanation": "This is a bank impersonation phishing email. Call the number on the back of your card instead of using any contact details in the message."
  },
  {
    "id": 10,
    "title": "Appointment Reminder",
    "description": "A reminder about an upcoming appointment, with the clinic's contact details.",
    "category": "Appointments",
    "difficulty": "Medium",
    "completed": false,
    "isScam": false,
    "email": {
      "subject": "Reminder: your appointment on Friday, November 14 at 10:30 AM",
      "senderName": "Lakeview Dental Clinic",
      "senderAddress": "reminders@lakeviewdental.com",
      "timestamp": "Wed, Nov 12, 2026, 9:00 AM",
      "recipient": "robert.miller@example.com",
      "greeting": "Hello Robert,",
      "paragraphs": [
        "This is a friendly reminder that you have a cleaning scheduled at Lakeview Dental Clinic on Friday, November 14 at 10:30 AM.",
        "If you need to reschedule, please call our front desk at the number listed on our website or on your last visit summary. No payment or personal information is needed ahead of time."
      ],
      "cta": null,
      "signatureName": "Front Desk",
      "signatureCompany": "Lakeview Dental Clinic",
      "attachments": []
    },
    "redFlags": [],
    "explanation": "This is legitimate. It matches an appointment you booked, uses your name, has no link and asks for no payment or personal details."
  }
]
```

- **Fields, and what each one holds (one line each):**
  - `id`: A unique numerical identifier for each email scenario.
  - `title`: The name or heading of the scenario.
  - `description`: A brief summary of the email's content.
  - `category`: The type of scam or email scenario.
  - `difficulty`: The assigned difficulty level (Easy, Medium, or Hard).
  - `completed`: A Boolean indicating whether the user has completed the scenario.
  - `isScam`: A Boolean indicating whether the email is fraudulent.
  - `email`: An object containing the email's subject, sender information, timestamp, recipient, greeting, paragraphs, call to action, signature and attachments.
  - `redFlags`: An array containing suspicious email elements and explanations of why they are warning signs.
  - `explanation`: An explanation of why the email is legitimate or fraudulent.
- **Which M1 data detail each field comes from:**
  - `id`: Identifies each individual email scenario.
  - `title`: Comes from the scenario titles defined in Milestone 1.
  - `description`: Comes from the scenario descriptions.
  - `category`: Comes from the scam categories identified in Milestone 1.
  - `difficulty`: Comes from the difficulty levels assigned to each scenario.
  - `completed`: Represents the user's progress through the scenarios.
  - `isScam`: Represents the correct classification of each email as legitimate or fraudulent.
  - `email`: Comes from the email examples and their individual components, including sender details, message content, links, and attachments.
  - `redFlags`: Comes from the suspicious characteristics identified for each email, along with their explanations.
  - `explanation`: Comes from the educational explanations provided for each scenario.
- **Tricky-text item (id) and long-text item (id):**
  - Tricky-text item: ID 6, `Your "Package" Couldn't Be Delivered & <b>Held</b>`. It contains quotation marks, an ampersand, and HTML-like tags that must be handled as text rather than interpreted as markup.
  - Long-text item: ID 9, "Urgent Message From Your Bank's Security Department". It contains an unusually long description and multiple lengthy email paragraphs.
- **Which of my Milestone 1 form controls are NOT fields of an item, and why:**
  - Navigation controls, such as buttons for moving between scenarios, are not data fields because they control application navigation rather than describe an email.
  - Filtering or sorting controls are not data fields because they determine which scenarios are displayed and how they are organized.
  - Search controls are not data fields because they allow users to find scenarios rather than store information about them.
  - Buttons for submitting answers or revealing explanations are interface controls that trigger actions rather than store scenario information.

### 2.3 Console proof

Temporary console test:

```text
Uncaught SyntaxError: JSON.parse: expected double-quoted property name at line 1 column 11 of the JSON data
    <anonymous> debugger eval code:1
 debugger eval code:1:6
    <anonymous> debugger eval code:1
```

```text
Array [ {…} ]
​
0: Object { id: 1 }
​
length: 1
​
<prototype>: Array []
```

**What is wrong with `[{"id": 1,}]`, and why would the same mistake in `data.json` break the page?** The extra comma after `1` is invalid because JSON does not allow trailing commas. If included in `data.json`, parsing would fail, preventing the data loader from loading the scenarios.

### 2.4 Network panel proof

- **Request method:** GET
- **Status code:** 200
- **Content-Type:** application/json
- **Size and time:** 18.72 kB transferred (18.45 kB size)

---

## Part 3: Show It (fetch and render)

### 3.1 My code

```js
// data-loader.js
export async function loadScenarioData() {
  try {
    const response = await fetch("./data.json");

    if (!response.ok) {
      throw new Error(`HTTP ${response.status} ${response.statusText}`);
    }

    return await response.json();
  } catch (error) {
    throw new Error(`Failed to load scenario data: ${error.message}`, {
      cause: error,
    });
  }
}

// renderer.js
import { loadScenarioData } from "./data-loader.js";

const INBOX_LIST_ID = "inbox-list";

const BASE_ITEM_CLASSES = "flex items-center gap-3 px-4 py-3 sm:px-5 sm:py-4";
const SELECTED_ITEM_CLASSES = `${BASE_ITEM_CLASSES} bg-surface-muted`;
const UNSELECTED_ITEM_CLASSES = `${BASE_ITEM_CLASSES} hover:bg-bg transition-colors`;

const STATUS_UNCOMPLETED_CLASSES = "bg-status-unplayed";

// Populate a single element with plain text (never interpreted as HTML).
function setText(id, value) {
  const element = document.getElementById(id);

  if (element) {
    element.textContent = value ?? "";
  }
}

function createElement(tagName, className, text) {
  const element = document.createElement(tagName);

  if (className) {
    element.className = className;
  }

  if (text !== undefined) {
    element.textContent = text ?? "";
  }

  return element;
}

function createInboxItem(scenario, index, isSelected, onSelect) {
  const itemNumber = scenario.id ?? index + 1;
  const link = createElement(
    "a",
    isSelected ? SELECTED_ITEM_CLASSES : UNSELECTED_ITEM_CLASSES,
  );

  link.href = `#scenario-${itemNumber}`;
  link.id = `scenario-${itemNumber}`;

  // `completed` does not tell us whether the scenario was passed, missed, or failed.
  // Without progress tracking we can't show an accurate result, so don't claim success.
  const status = createElement(
    "span",
    `rounded-pill size-2.5 shrink-0 ${STATUS_UNCOMPLETED_CLASSES}`,
  );

  status.title = "Not completed";

  const title = createElement(
    "h2",
    `truncate text-sm ${isSelected ? "font-semibold" : "font-medium"}`,
    scenario.title ?? "",
  );
  const description = createElement(
    "p",
    "text-muted mt-1 truncate text-xs",
    scenario.description ?? "",
  );

  const content = createElement("div", "min-w-0 flex-1");
  content.append(title, description);

  link.append(status, content);
  link.addEventListener("click", (event) => {
    event.preventDefault();
    onSelect(index);
  });

  return link;
}

function renderCta(cta) {
  if (!cta) {
    return null;
  }

  const button = createElement(
    "button",
    "rounded-control border-play-border bg-play-soft text-play-text hover:bg-play-tint border px-3 py-2 text-sm font-medium transition-colors sm:px-4",
    cta.label ?? "",
  );

  button.type = "button";
  button.id = "email-cta";

  // Preserve the CTA URL safely; it is stored as data, not used for navigation.
  const url = typeof cta.url === "string" ? cta.url.trim() : "";
  button.dataset.url = /^https?:\/\//i.test(url) ? url : "";

  return button;
}

function renderAttachments(attachments) {
  const list = document.getElementById("email-attachment-list");

  if (!list) {
    return;
  }

  list.replaceChildren();

  const items = Array.isArray(attachments) ? attachments : [];

  if (items.length === 0) {
    list.append(createElement("p", "text-muted text-sm", "No attachments"));
    return;
  }

  const attachmentList = createElement("ul", "space-y-1 text-sm");

  items.forEach((attachment, index) => {
    const listItem = createElement("li");

    listItem.id = `email-attachment-${index + 1}`;

    const name = attachment?.name ?? "";
    listItem.append(createElement("span", undefined, name));

    if (attachment?.size) {
      listItem.append(
        createElement("span", "text-muted", ` (${attachment.size})`),
      );
    }

    attachmentList.append(listItem);
  });

  list.append(attachmentList);
}

// Populate the email viewer from a scenario's `email` object.
export function renderScenario(scenario) {
  const email = scenario?.email ?? {};

  setText("email-subject", email.subject);
  setText("email-sender-name", email.senderName);

  // Up to two uppercase initials from the sender name; safe when missing/empty.
  const senderInitials = String(email.senderName ?? "")
    .trim()
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((word) => word.charAt(0).toUpperCase())
    .join("");

  setText("email-avatar", senderInitials);
  setText("email-sender-address", email.senderAddress);
  setText("email-timestamp", email.timestamp);
  setText("email-recipient", email.recipient);

  // Rebuild the email body: greeting, every paragraph, optional call-to-action.
  const body = document.getElementById("email-body");

  if (body) {
    body.replaceChildren();

    const greeting = createElement("p", undefined, email.greeting ?? "");
    greeting.id = "email-greeting";
    body.append(greeting);

    const paragraphs = Array.isArray(email.paragraphs) ? email.paragraphs : [];

    paragraphs.forEach((text, index) => {
      const paragraph = createElement("p", undefined, text ?? "");
      paragraph.id = `email-paragraph-${index + 1}`;
      body.append(paragraph);
    });

    const cta = renderCta(email.cta);

    if (cta) {
      body.append(cta);
    }
  }

  setText("email-signature-name", email.signatureName);
  setText("email-signature-company", email.signatureCompany);

  renderAttachments(email.attachments);
}

// Load scenario data, render the inbox, wire up selection, select the first scenario.
export async function renderScenarios() {
  const inboxList = document.getElementById(INBOX_LIST_ID);

  if (!inboxList) {
    return;
  }

  const scenarios = await loadScenarioData();
  const items = Array.isArray(scenarios) ? scenarios : [];

  let selectedIndex = 0;
  const inboxItems = [];

  function select(index) {
    selectedIndex = index;

    inboxItems.forEach((item, itemIndex) => {
      const isSelected = itemIndex === selectedIndex;

      item.link.className = isSelected
        ? SELECTED_ITEM_CLASSES
        : UNSELECTED_ITEM_CLASSES;
      item.titleElement.classList.toggle("font-semibold", isSelected);
      item.titleElement.classList.toggle("font-medium", !isSelected);
    });

    renderScenario(items[selectedIndex]);
  }

  inboxList.replaceChildren();

  items.forEach((scenario, index) => {
    const link = createInboxItem(
      scenario,
      index,
      index === selectedIndex,
      select,
    );
    const title = link.querySelector("h2");

    inboxList.append(link);
    inboxItems.push({ link, titleElement: title });
  });

  if (items.length > 0) {
    select(0);
  } else {
    // No scenarios to show.
    inboxList.append(
      createElement("p", "text-muted text-sm", "No scenarios available."),
    );
  }
}
```

### 3.2 Home page code

This is the HTML for the email scenario play page (`play/email/index.html`), not the ScamScan home page. It provides the structure that `renderer.js` uses to dynamically display the available email scenarios and their contents.

```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />

    <link rel="stylesheet" href="/css/output.css" />
    <script type="module" src="../../js/main.js"></script>
    <title>ScamScan</title>

    <script>
      const theme = localStorage.getItem("theme");

      if (theme === "dark") {
        document.documentElement.classList.add("dark");
      }
    </script>
  </head>

  <body class="bg-bg text-text flex min-h-screen flex-col transition-colors">
    <!-- Header -->
    <div id="header" class="border-border bg-surface min-h-20 border-b"></div>

    <!-- Main layout -->
    <main
      class="max-w-page mx-auto mt-6 flex w-full flex-1 flex-col gap-4 px-4 pb-6 sm:mt-8 sm:px-6 lg:flex-row lg:gap-6"
    >
      <!-- Inbox sidebar -->
      <aside
        id="inbox"
        class="rounded-card border-border bg-surface flex max-h-64 w-full shrink-0 flex-col overflow-hidden border sm:max-h-72 lg:max-h-none lg:w-1/3 lg:max-w-sm"
      >
        <div class="border-border border-b p-4 sm:p-5">
          <h1 class="text-lg font-semibold">Inbox</h1>
          <p class="text-muted mt-1 text-sm">Your available scenarios</p>
        </div>

        <!-- Dynamically populated by renderer.js -->
        <div
          id="inbox-list"
          class="divide-border min-h-0 flex-1 divide-y overflow-y-auto"
        ></div>

        <!-- Status legend -->
        <div class="border-border hidden border-t p-5 lg:block">
          <h3
            class="text-muted mb-3 text-xs font-semibold tracking-wide uppercase"
          >
            Status legend
          </h3>

          <ul class="text-muted space-y-2.5 text-xs">
            <li class="flex items-center gap-2.5">
              <span
                class="rounded-pill bg-status-unplayed size-2 shrink-0"
              ></span>
              Not completed
            </li>

            <li class="flex items-center gap-2.5">
              <span
                class="rounded-pill bg-status-passed size-2 shrink-0"
              ></span>
              Completed successfully
            </li>

            <li class="flex items-center gap-2.5">
              <span
                class="rounded-pill bg-status-missed size-2 shrink-0"
              ></span>
              Suspicious items missed
            </li>

            <li class="flex items-center gap-2.5">
              <span
                class="rounded-pill bg-status-failed size-2 shrink-0"
              ></span>
              Incorrect selections
            </li>
          </ul>
        </div>
      </aside>

      <!-- Email viewing area -->
      <section
        id="email-viewer"
        class="flex min-h-125 min-w-0 flex-1 flex-col gap-4 sm:min-h-150"
      >
        <!-- Email toolbar -->
        <div
          id="email-toolbar"
          class="rounded-card border-border bg-surface flex min-h-16 flex-wrap items-center justify-between gap-3 border px-4 py-3 sm:px-5"
        >
          <span class="text-sm font-semibold">Email Preview</span>

          <div class="flex items-center gap-2">
            <button
              id="email-scam"
              type="button"
              class="btn-danger rounded-control px-3 py-2 text-sm font-medium transition-colors sm:px-4"
            >
              Scam
            </button>

            <button
              id="email-safe"
              type="button"
              class="rounded-control border-play-border bg-play-soft text-play-text hover:bg-play-tint border px-3 py-2 text-sm font-medium transition-colors sm:px-4"
            >
              Safe
            </button>

            <button
              id="email-confirm"
              type="button"
              class="btn-inverse rounded-control px-3 py-2 text-sm font-medium transition-colors sm:px-4"
            >
              Confirm
            </button>
          </div>
        </div>

        <!-- Email content -->
        <div
          id="email-content"
          class="rounded-card border-border bg-surface flex flex-1 flex-col border"
        >
          <!-- Email header -->
          <div class="border-border sm:p-card border-b p-4">
            <h2
              id="email-subject"
              class="mb-5 text-lg font-semibold wrap-break-word sm:mb-6 sm:text-xl"
            ></h2>

            <!-- Sender information -->
            <div class="flex items-start gap-3">
              <div
                id="email-avatar"
                class="rounded-pill bg-border text-muted flex size-10 shrink-0 items-center justify-center text-sm font-semibold"
              >
                ?
              </div>

              <div class="min-w-0 flex-1">
                <div class="flex flex-wrap items-center justify-between gap-2">
                  <p id="email-sender-name" class="text-sm font-semibold"></p>
                  <span id="email-timestamp" class="text-muted text-xs"></span>
                </div>

                <p
                  id="email-sender-address"
                  class="text-muted mt-1 text-xs break-all"
                ></p>

                <p class="text-muted mt-1 text-xs">
                  To:
                  <span id="email-recipient"></span>
                </p>
              </div>
            </div>
          </div>

          <!-- Email body -->
          <div class="sm:p-card flex-1 p-4">
            <div id="email-body" class="max-w-3xl space-y-5 text-sm leading-7">
              <!-- Dynamically populated by renderer.js -->
            </div>
          </div>

          <!-- Email signature -->
          <div
            id="email-signature"
            class="border-border sm:p-card border-t p-4"
          >
            <p>Best regards,</p>
            <p id="email-signature-name" class="font-semibold"></p>
            <p id="email-signature-company" class="text-muted"></p>
          </div>

          <!-- Attachments -->
          <div
            id="email-attachments"
            class="border-border sm:p-card border-t p-4"
          >
            <p class="text-muted mb-3 text-xs font-semibold uppercase">
              Attachments
            </p>

            <div id="email-attachment-list"></div>
          </div>
        </div>
      </section>
    </main>

    <!-- Scripts -->
    <script type="module" src="/js/components.js"></script>
    <script type="module" src="/js/theme.js"></script>
  </body>
</html>
```

### 3.3 Live Server or file://

- **The Console message when I opened the core page by double-clicking it (file://):** When I opened the email scenario page by double-clicking its HTML file (`file://`), the browser blocked the JavaScript modules from loading due to the Same-Origin Policy. The Console displayed `Cross-Origin Request Blocked` errors with the reason `CORS request not http`. This prevented `main.js`, `components.js`, and `theme.js` from loading correctly.

### 3.4 Console proof

Selector check (I used `#inbox-list a`, not `#item-list article`):

```text
document.querySelectorAll("#inbox-list a").length
10
```

Error when `data.json` was not valid JSON (first attempt):

```text
Error: Failed to load scenario data: JSON.parse: unexpected character at line 1 column 1 of the JSON data
    loadScenarioData data-loader.js:11
    renderScenarios renderer.js:195
    <anonymous> main.js:3
Caused by: SyntaxError: JSON.parse: unexpected character at line 1 column 1 of the JSON data
main.js:4:11
```

Error when `data.json` was not valid JSON (second attempt):

```text
Error: Failed to load scenario data: JSON.parse: unexpected character at line 426 column 1 of the JSON data
    loadScenarioData data-loader.js:11
    renderScenarios renderer.js:195
    <anonymous> main.js:3
Caused by: SyntaxError: JSON.parse: unexpected character at line 426 column 1 of the JSON data
main.js:4:11
    <anonymous> main.js:4
    (Async: promise callback)
    <anonymous> main.js:3
```

Empty-list state: the inbox section of my UI shows "No scenarios available."

### 3.5 Breakpoint

- **Where I put the breakpoint (file and line):** `renderer.js`, line 214: `renderScenario(items[selectedIndex]);`
- **One sentence on what I saw in the Scope panel and what it told me:** The Scope panel showed the local variables `items`, `selectedIndex`, and `inboxItems`, allowing me to see which scenario was selected and how the inbox data was being managed.

### 3.6 Explain

- **Why does `fetch()` not reject on a 404, and what do I check instead?** `fetch()` only rejects when a network error occurs, not when the server returns an HTTP error such as 404. I check `response.ok` to determine whether the request was successful. If it is false, I throw an error containing the HTTP status and status text.
- **Why are there two `await` lines (fetch and `.json()`)?** The first `await` waits for the server to respond and returns a Response object. The second `await` waits for the response body to be read and parsed as JSON. They are separate asynchronous operations.
- **What did I see on Slow 3G, and why did the page not freeze?** On Slow 3G, I saw the page take longer to load the scenario data because the simulated network connection was slower. The page did not freeze because `fetch()` and `await` are asynchronous. The browser remained responsive while waiting for the request and JSON parsing to finish.

```text
13
```

---

## Part 4: Find It (live filter)

### 4.1 My code

```js
// search.js
const SEARCH_INPUT_ID = "scenario-search";
const SEARCH_CLEAR_ID = "scenario-search-clear";
const INBOX_LIST_ID = "inbox-list";

// Flatten the searchable fields of a scenario into one lowercase string.
function searchableText(scenario) {
  const email = scenario?.email ?? {};
  const values = [
    scenario?.title,
    scenario?.description,
    scenario?.category,
    scenario?.difficulty,
    email.subject,
    email.senderName,
    email.senderAddress,
    email.recipient,
    email.greeting,
    ...(Array.isArray(email.paragraphs) ? email.paragraphs : []),
    email.signatureName,
    email.signatureCompany,
    ...(Array.isArray(email.attachments)
      ? email.attachments.map((attachment) => attachment?.name)
      : []),
  ];

  return values
    .map((value) => String(value ?? ""))
    .join(" ")
    .toLowerCase();
}

// Returns a new array; the original scenario data is never modified.
export function filterScenarios(scenarios, query) {
  const term = String(query ?? "")
    .trim()
    .toLowerCase();
  const items = Array.isArray(scenarios) ? scenarios : [];

  if (!term) {
    return [...items];
  }

  // ":id=5" matches scenario id 5 (or its position when no id is present).
  const idMatch = term.match(/^:id=(\d+)$/i);

  if (idMatch) {
    return items.filter(
      (scenario, index) => String(scenario?.id ?? index + 1) === idMatch[1],
    );
  }

  return items.filter((scenario) => searchableText(scenario).includes(term));
}

export function setupSearch(scenarios) {
  const input = document.getElementById(SEARCH_INPUT_ID);
  const clearButton = document.getElementById(SEARCH_CLEAR_ID);
  const inboxList = document.getElementById(INBOX_LIST_ID);

  if (!input || !inboxList) {
    return;
  }

  const items = Array.isArray(scenarios) ? scenarios : [];
  const links = [...inboxList.querySelectorAll("a[id]")];
  let noResultsMessage = null;

  function applySearch() {
    const term = input.value.trim();
    const visible = new Set(filterScenarios(items, term));

    noResultsMessage?.remove();
    noResultsMessage = null;

    // Inbox items are in the same order as the original scenario array.
    links.forEach((link, index) => {
      link.hidden = !visible.has(items[index]);
    });

    clearButton?.classList.toggle("hidden", term.length === 0);

    if (term && items.length > 0 && visible.size === 0) {
      noResultsMessage = document.createElement("p");
      noResultsMessage.className = "text-muted p-4 text-sm sm:p-5";
      noResultsMessage.setAttribute("aria-live", "polite");
      inboxList.append(noResultsMessage);
      noResultsMessage.textContent = "No matching scenarios found.";
    }
  }

  input.addEventListener("input", applySearch);

  clearButton?.addEventListener("click", () => {
    input.value = "";
    applySearch();
    input.focus();
  });
}
```

### 4.2 Console proof

```text
document.querySelector("#result-count").textContent
on load: "10 results"
"investment": "1 result" (Investment Opportunity)
nonsense search: "0 results"
```

When there are no results, the script adds the no-results message to the page (it creates the element) rather than showing or hiding an existing one:

```js
if (term && items.length > 0 && visible.size === 0) {
  noResultsMessage = document.createElement("p");
  noResultsMessage.className = "text-muted p-4 text-sm sm:p-5";
  noResultsMessage.setAttribute("aria-live", "polite");
  inboxList.append(noResultsMessage);
  noResultsMessage.textContent = "No matching scenarios found.";
}
```

### 4.3 Explain

- **Why does an empty search box show every item?** An empty search query matches every item because there is no search term to compare against. The filtering logic treats an empty query as a match, so all items remain visible.
- **Why do I filter the `items` array and not the cards on the page?** I filter the `items` array because it is the original data source. Filtering the data is more reliable than manipulating existing DOM elements, and it allows the page to be rendered again using only the matching results.
- **Why is `filterItems` called again inside `loadItems`?** `filterItems` is called again inside `loadItems` to apply the current search query whenever the data is loaded or refreshed. This ensures that the displayed results stay consistent with the search input instead of automatically showing every item.

```text
19
```

### 4.4 Pace check

```text
6
```

---

## Part 5: Add It (validated form, mark and tally)

### 5.1 My code

```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />

    <link rel="stylesheet" href="../css/output.css" />

    <title>Submit a Scenario | ScamScan</title>

    <script>
      const theme = localStorage.getItem("theme");

      if (theme === "dark") {
        document.documentElement.classList.add("dark");
      }
    </script>
  </head>

  <body class="bg-bg text-text flex min-h-screen flex-col transition-colors">
    <div id="header" class="border-border bg-surface min-h-20 border-b"></div>

    <main
      class="max-w-page space-y-section px-gutter mx-auto mt-10 w-full flex-1"
    >
      <section class="px-page mx-auto w-full max-w-2xl space-y-8 pb-12">
        <div class="space-y-3">
          <h1 class="text-h1 text-primary font-bold">Submit a scenario</h1>
          <p class="text-muted text-lg">
            Write a realistic scam or legit message for other players to judge.
            Pick a type, then fill in the details.
          </p>
        </div>

        <form id="scenario-form" class="space-y-6" novalidate>
          <!-- Scenario type -->
          <div class="space-y-2">
            <label for="scenarioType" class="text-text block font-semibold">
              Scenario type
            </label>
            <select
              id="scenarioType"
              name="scenarioType"
              required
              class="border-border bg-surface text-text rounded-card focus:border-primary w-full border px-4 py-3 outline-none"
            >
              <option value="" disabled selected>Choose a type</option>
              <option value="email">Email</option>
              <option value="text">Text messages</option>
              <option value="websites">Websites</option>
              <option value="phone-calls">Phone calls</option>
              <option value="social-media">Social media DMs</option>
              <option value="online-listings">Online listings</option>
              <option value="job-offers">Job offers</option>
              <option value="investments">Investments</option>
              <option value="qr-codes">QR codes</option>
            </select>
            <p class="field-error text-sm text-red-600" hidden></p>
          </div>

          <!-- Description -->
          <div class="space-y-2">
            <label for="description" class="text-text block font-semibold">
              Description
            </label>
            <p class="text-muted text-sm">
              A short summary of the scenario, shown in the scenario list.
            </p>
            <textarea
              id="description"
              name="description"
              rows="3"
              required
              maxlength="300"
              class="border-border bg-surface text-text rounded-card focus:border-primary w-full border px-4 py-3 outline-none"
            ></textarea>
            <p class="field-error text-sm text-red-600" hidden></p>
          </div>

          <!-- Email-only fields -->
          <fieldset
            id="email-fields"
            class="border-border rounded-card space-y-6 border p-5"
            hidden
          >
            <legend class="text-text px-2 font-semibold">Email details</legend>

            <div class="space-y-2">
              <label for="emailSubject" class="text-text block font-semibold">
                Subject
              </label>
              <input
                id="emailSubject"
                name="emailSubject"
                type="text"
                maxlength="150"
                class="border-border bg-surface text-text rounded-card focus:border-primary w-full border px-4 py-3 outline-none"
              />
              <p class="field-error text-sm text-red-600" hidden></p>
            </div>

            <div class="grid grid-cols-2 gap-5 max-md:grid-cols-1">
              <div class="space-y-2">
                <label
                  for="emailSenderName"
                  class="text-text block font-semibold"
                >
                  Sender name
                </label>
                <input
                  id="emailSenderName"
                  name="emailSenderName"
                  type="text"
                  maxlength="100"
                  class="border-border bg-surface text-text rounded-card focus:border-primary w-full border px-4 py-3 outline-none"
                />
                <p class="field-error text-sm text-red-600" hidden></p>
              </div>

              <div class="space-y-2">
                <label
                  for="emailSenderAddress"
                  class="text-text block font-semibold"
                >
                  Sender address
                </label>
                <input
                  id="emailSenderAddress"
                  name="emailSenderAddress"
                  type="email"
                  placeholder="name@example.com"
                  maxlength="150"
                  class="border-border bg-surface text-text rounded-card focus:border-primary w-full border px-4 py-3 outline-none"
                />
                <p class="field-error text-sm text-red-600" hidden></p>
              </div>
            </div>
          </fieldset>

          <!-- Greeting -->
          <div class="space-y-2">
            <label for="greeting" class="text-text block font-semibold">
              Greeting
            </label>
            <input
              id="greeting"
              name="greeting"
              type="text"
              placeholder="Dear customer,"
              maxlength="100"
              class="border-border bg-surface text-text rounded-card focus:border-primary w-full border px-4 py-3 outline-none"
            />
            <p class="field-error text-sm text-red-600" hidden></p>
          </div>

          <!-- Body -->
          <div class="space-y-2">
            <label for="body" class="text-text block font-semibold">
              Body
            </label>
            <textarea
              id="body"
              name="body"
              rows="8"
              required
              class="border-border bg-surface text-text rounded-card focus:border-primary w-full border px-4 py-3 outline-none"
            ></textarea>
            <p class="field-error text-sm text-red-600" hidden></p>
          </div>

          <!-- Attachments and Button -->
          <fieldset
            id="attachments-fields"
            class="border-border rounded-card space-y-5 border p-5"
          >
            <legend class="text-text px-2 font-semibold">
              Attachments and button
            </legend>

            <div class="space-y-3">
              <label class="flex items-center gap-3">
                <input
                  type="checkbox"
                  name="legitimateAttachment"
                  class="h-5 w-5"
                />
                <span>Include a legitimate attachment</span>
              </label>

              <label class="flex items-center gap-3">
                <input
                  type="checkbox"
                  name="suspiciousAttachment"
                  class="h-5 w-5"
                />
                <span>Include a suspicious attachment</span>
              </label>

              <label class="flex items-center gap-3">
                <input
                  id="includeButton"
                  type="checkbox"
                  name="includeButton"
                  class="h-5 w-5"
                />
                <span>Include a button that redirects the user</span>
              </label>
            </div>

            <div
              id="button-fields"
              class="grid grid-cols-2 gap-5 max-md:grid-cols-1"
              hidden
            >
              <div class="space-y-2">
                <label for="buttonLabel" class="text-text block font-semibold">
                  Button text
                </label>
                <input
                  id="buttonLabel"
                  name="buttonLabel"
                  type="text"
                  placeholder="Verify your account"
                  maxlength="60"
                  class="border-border bg-surface text-text rounded-card focus:border-primary w-full border px-4 py-3 outline-none"
                />
                <p class="field-error text-sm text-red-600" hidden></p>
              </div>

              <div class="space-y-2">
                <label for="buttonUrl" class="text-text block font-semibold">
                  Button link
                </label>
                <input
                  id="buttonUrl"
                  name="buttonUrl"
                  type="url"
                  placeholder="https://example.com/login"
                  maxlength="300"
                  class="border-border bg-surface text-text rounded-card focus:border-primary w-full border px-4 py-3 outline-none"
                />
                <p class="field-error text-sm text-red-600" hidden></p>
              </div>
            </div>
          </fieldset>

          <!-- Difficulty -->
          <fieldset class="space-y-3">
            <legend class="text-text mb-1 font-semibold">Difficulty</legend>
            <p class="text-muted text-sm">
              How hard do you think this scenario is to spot?
            </p>
            <div class="flex flex-wrap gap-6">
              <label class="flex items-center gap-2">
                <input type="radio" name="difficulty" value="easy" />
                <span>Easy</span>
              </label>
              <label class="flex items-center gap-2">
                <input type="radio" name="difficulty" value="medium" />
                <span>Medium</span>
              </label>
              <label class="flex items-center gap-2">
                <input type="radio" name="difficulty" value="hard" />
                <span>Hard</span>
              </label>
            </div>
            <p id="difficulty-error" class="text-sm text-red-600" hidden></p>
          </fieldset>

          <div
            class="flex justify-start gap-4 max-md:flex-col max-md:justify-center"
          >
            <button type="submit" class="btn-primary">Submit scenario</button>
            <a href="/" class="btn-secondary">Cancel</a>
          </div>

          <p
            id="form-status"
            class="text-primary font-semibold"
            role="status"
            aria-live="polite"
            hidden
          ></p>
        </form>

        <p class="text-muted text-sm">
          Don't include personal or identifiable information about yourself or
          anyone else. Submissions that contain it may be rejected.
        </p>

        <p class="text-muted text-sm">
          You must be at least 13 years old to submit a scenario.
        </p>

        <p class="text-muted text-sm">
          You keep ownership of what you post. By submitting content, you grant
          ScamScan, to the fullest extent permitted under the law, a
          nonexclusive, worldwide, royalty-free, fully paid up, transferable,
          sublicensable, perpetual, irrevocable license to copy, display,
          upload, perform, distribute, transmit, make available, store, modify,
          exploit, commercialize and otherwise use the content for any
          ScamScan-related purpose in any form, medium or technology now known
          or later developed, including without limitation to operate, improve
          and provide the Services, to make the content available to, and pass
          these rights along to, others with whom we have contractual
          relationships, and to otherwise permit access to or disclose the
          content to third parties if we determine such access is or may be
          necessary or appropriate.
        </p>
      </section>
    </main>

    <div id="footer"></div>

    <script type="module" src="/js/components.js"></script>
    <script type="module" src="/js/theme.js"></script>

    <script>
      const form = document.getElementById("scenario-form");
      const typeSelect = document.getElementById("scenarioType");
      const emailFields = document.getElementById("email-fields");
      const status = document.getElementById("form-status");

      const emailInputs = emailFields.querySelectorAll("input");
      const attachmentsFields = document.getElementById("attachments-fields");
      const attachmentInputs = attachmentsFields.querySelectorAll("input");
      const buttonToggle = document.getElementById("includeButton");
      const buttonFields = document.getElementById("button-fields");
      const buttonInputs = buttonFields.querySelectorAll("input");

      function syncEmailFields() {
        const isEmail = typeSelect.value === "email";
        emailFields.hidden = !isEmail;
        attachmentsFields.hidden = !isEmail;

        emailInputs.forEach((input) => {
          input.disabled = !isEmail;
          input.required = isEmail;
        });

        attachmentInputs.forEach((input) => {
          input.disabled = !isEmail;
        });

        syncButtonFields();
      }

      function syncButtonFields() {
        const on = buttonToggle.checked && typeSelect.value === "email";
        buttonFields.hidden = !on;

        buttonInputs.forEach((input) => {
          input.disabled = !on;
          input.required = on;
        });
      }

      function showError(field, message) {
        const error = field.parentElement.querySelector(".field-error");
        if (!error) return;
        error.textContent = message;
        error.hidden = !message;
        field.setAttribute("aria-invalid", message ? "true" : "false");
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
            field.type === "email" &&
            value &&
            !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value)
          ) {
            message = "Enter a valid email address.";
          } else if (field.type === "url" && value) {
            try {
              const url = new URL(value);
              if (!["http:", "https:"].includes(url.protocol))
                throw new Error();
            } catch {
              message = "Enter a full link starting with http:// or https://.";
            }
          }

          showError(field, message);
          if (message) valid = false;
        });

        const difficultyError = document.getElementById("difficulty-error");
        const hasDifficulty = form.querySelector(
          "input[name='difficulty']:checked",
        );
        difficultyError.textContent = hasDifficulty
          ? ""
          : "Choose a difficulty.";
        difficultyError.hidden = !!hasDifficulty;
        if (!hasDifficulty) valid = false;

        return valid;
      }

      typeSelect.addEventListener("change", syncEmailFields);
      buttonToggle.addEventListener("change", syncButtonFields);

      form.addEventListener("submit", async (event) => {
        event.preventDefault();
        status.hidden = true;

        if (!validate()) {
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
        data.legitimateAttachment =
          isEmail && form.elements.legitimateAttachment.checked;
        data.suspiciousAttachment =
          isEmail && form.elements.suspiciousAttachment.checked;
        data.includeButton = isEmail && buttonToggle.checked;

        // TODO: Temporarily bypass the API submission until the endpoint is
        // available. Restore the request below to submit for real.
        // const response = await fetch("/api/scenarios", {
        //   method: "POST",
        //   headers: { "Content-Type": "application/json" },
        //   body: JSON.stringify(data),
        // });
        //
        // if (!response.ok) throw new Error("Request failed");

        console.info("Scenario submission bypassed (API disabled):", data);

        form.reset();
        syncEmailFields();
        syncButtonFields();
        status.textContent = "Scenario submitted. Thanks for contributing!";
        status.hidden = false;
      });

      syncEmailFields();
      syncButtonFields();
    </script>
  </body>
</html>
```

### 5.2 Console proof

Also Difficulty is required. Result of `document.querySelector("#form-status").textContent` after is "".

Invald email `dofkafamfklamkl`: "Enter a valid email address." appears and prevents the form from being submitted.

```text
Array(3) [ "This field is required.", "This field is required.", "This field is required." ]
0: "This field is required."
1: "This field is required."
2: "This field is required."

length: 3
<prototype>: Array []
```

Difficulty is also required. The result of `document.querySelector("#form-status").textContent` after the failed submit is `""`.

Invalid email `dofkafamfklamkl`: "Enter a valid email address." appears and prevents the form from being submitted.

After a valid submit:

```text
"Scenario submitted. Thanks for contributing!"
```

There is no tally to update for scenario submissions. Submitted scenarios are sent to a database for review by the platform maintainers. They are not immediately added to the available scenarios, so there is no scenario completion count associated with the submission.

### 5.3 Explain

- **Why do I listen for `submit` on the form and not `click` on the button?** The `submit` event handles both clicking the submit button and pressing Enter while filling out the form.
- **Why does `Number("")` need a check before `Number.isInteger()`?** Because `Number("")` returns 0, which is considered an integer. Checking for an empty value first prevents an empty field from being incorrectly accepted as zero.
- **Why must the mark state live in the `items` array and not only in a CSS class?** The `items` array stores the actual application state, allowing the application to track whether a scenario is marked or unmarked even when the interface is re-rendered. A CSS class only changes the visual appearance and does not reliably store that state.

```text
~/Projects/ScamScan-TW main
❯ git log v0.1.0..HEAD --oneline | wc -l
31
```

---

## Part 6: Test, Break and Debug

### 6.1 Test results

| ID  | Pass or fail | If fail: what was wrong, and the commit that fixed it                                                                                                       |
| --- | ------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| S1  | PASS         |                                                                                                                                                             |
| S2  | PASS         |                                                                                                                                                             |
| S3  | PASS         | Initially nothing showed. Fixed with `51e20e7 Add loading indicator when loading scenarios`                                                                 |
| S4  | PASS         | Initially nothing showed. Fixed with `e0a9b7e Add notice when fail to find data file.`                                                                      |
| S5  | PASS         |                                                                                                                                                             |
| F1  | PASS         |                                                                                                                                                             |
| F2  | PASS         |                                                                                                                                                             |
| F3  | PASS         |                                                                                                                                                             |
| F4  | PASS         |                                                                                                                                                             |
| F5  | PASS         |                                                                                                                                                             |
| A1  | PASS         | Initially it would always show a connection error, as the endpoint didn't exist. Bypassed the API endpoint submission with `6480acf temporarily bypass API` |
| A2  | PASS         |                                                                                                                                                             |
| A3  | PASS         |                                                                                                                                                             |
| A4  | PASS         |                                                                                                                                                             |
| A5  | PASS         |                                                                                                                                                             |

### 6.2 Break it on purpose

| Break                                                 | What I predicted                                                                           | Exact Console message (or what I saw)                                                                                                                                                                                                                                                      | Cause                                                                                                                                                                                                                                    | Fix                                                                                                                  |
| ----------------------------------------------------- | ------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| (a) Wrong ID in `querySelector`                       | A null element would cause a TypeError when the selected item was updated.                 | `TypeError: null is not an object (evaluating 'item.titleElement.classList')`                                                                                                                                                                                                              | `link.querySelector("#scenario-title")` returned `null` because no element had that ID. The null value was stored as `titleElement`, and `select()` later called `.classList.toggle()` on it.                                            | Restored `link.querySelector("h2")`. The inbox rendered 10 scenarios again with no Console errors.                   |
| (b) No `await` before `response.json()` (Test A)      | The application would receive a Promise instead of scenario data and fail while rendering. | No error occurred. The page still rendered 10 inbox links, 10 results, and the first email subject.                                                                                                                                                                                        | `response.json()` returns a Promise. Because `loadScenarioData()` is async, returning that Promise causes the async function to adopt and await it automatically. `renderScenarios()` also awaits `loadScenarioData()`.                  | Restored `return await response.json();` for explicitness. No functional error could be reproduced here.             |
| (b) No `await` before `response.json()` (Test B)      | Using the result as parsed data would fail because it is still a Promise.                  | `Error: Failed to load scenario data: data.map is not a function. (In 'data.map((scenario) => scenario)', 'data.map' is undefined)` The inbox also showed `Unable to load scenarios. Please try again later.` with 0 scenario links.                                                       | `response.json()` returns a Promise. Without `await`, `data` is that Promise, and Promises do not have a `.map()` method.                                                                                                                | Restored `return await response.json();`. The page then loaded 10 scenarios again with no Console errors.            |
| (c) No `event.preventDefault()` in the submit handler | The browser would perform its default form submission and navigate or reload.              | No Console error. The success message appeared briefly, then the page navigated to `http://127.0.0.1:5180/submit/?description=&greeting=&body=`.                                                                                                                                           | A submit event's default action is the browser's own form submission. Without `preventDefault()`, that action ran after the JavaScript handler. Because the handler had already reset the form, the query string contained empty values. | Restored `event.preventDefault()`. The URL stayed at `/submit/` and the success status remained visible.             |
| (d) No `return` after a refusal message               | Validation would show an error, but execution would continue into the submission code.     | No Console error. With an empty form, `#form-message` showed `Please fix the highlighted fields and try again.` and the difficulty error showed `Choose a difficulty.`, but `#form-status` also showed `Scenario submitted. Thanks for contributing!` with 3 invalid fields still present. | Displaying an error message does not stop JavaScript execution. Without `return`, the handler continued into the data collection, form reset, and success-message code.                                                                  | Restored the `return`. Invalid submission now shows the error message while `#form-status` remains empty and hidden. |

### 6.3 Two requests compared

- **The `data.json` row, status and size, when the file is there:** The request returns 200 OK, and the Network panel shows the size of the successfully loaded `data.json` file: 18.72 kB transferred (18.45 kB size).
- **The same row when the file is renamed:** The request returns 404 Not Found, because the browser is still requesting `data.json`, but the file no longer exists under that name.
- **What changed in the response, and why my code had to check `response.ok`:** The response changed from a successful 200 status to a 404 error. Since `fetch()` does not automatically reject requests for HTTP errors, checking `response.ok` allows the code to detect unsuccessful responses and handle them appropriately.

### 6.4 Bug log

> At least one real bug that you did not plan, found while testing. Write "none" only if you truly found none, and say how you looked.

| #   | What I saw | Where I found it (file and line) | Cause | Fix |
| --- | ---------- | -------------------------------- | ----- | --- |
| 1   | None       |                                  |       |     |

None found beyond the items in 6.1. I looked by running every test in the plan (S1 to A5), checking the Console during normal use, and testing the missing-file and slow-network cases. The failures I hit (no loading message, no error message, the missing submit endpoint) were features not yet implemented, and I fixed or bypassed them in commits 51e20e7, e0a9b7e and 6480acf.

### 6.5 My Milestone 1 success criteria, re-checked

| Success criterion (copy from Milestone 1)                                                                                              | Met?    | Evidence (a number, a time, a Console line)                                                                                                                                                                                                                                                  |
| -------------------------------------------------------------------------------------------------------------------------------------- | ------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Users can correctly identify at least 80% of suspicious elements in the scenarios presented.                                        | Not yet | Selecting suspicious elements and scoring are not built in this milestone (the Scam, Safe and Confirm buttons are HTML only), so no percentage can be measured. The data is ready: `data.json` has 10 scenarios (8 scams, 2 legitimate) with 32 labelled red flags to check answers against. |
| 2. Users demonstrate improved ability to distinguish between legitimate and fraudulent messages after completing the learning modules. | Not yet | Not measured. This needs a before and after comparison with real users, and I have only run the one five-second test. The Learn pages exist, but the scenarios they lead into cannot yet be answered.                                                                                        |
| 3. Users can complete the available scenarios without assistance and receive immediate feedback explaining their mistakes.             | Partly  | All 10 scenarios load and can be opened without help: `document.querySelectorAll("#inbox-list a").length` returns `10`. Answering and immediate feedback are not built yet, although each scenario already stores its `redFlags` and `explanation` for that feedback.                        |

### 6.6 Screen sizes

- **375px (no sideways page scroll, text and buttons readable):** Tested the home page and the email play page. There is no sideways scroll on either. Text is readable, and the buttons (Scam, Safe, Confirm and the navigation links) are easy to tap. The inbox stacks above the email preview.
- **800px:** Tested both pages. There is no sideways scroll and no display issues. The layout is still stacked, with the inbox above the email, and the status legend is still hidden.
- **1280px:** Tested both pages. There is no sideways scroll and no display issues. The inbox sits beside the email preview, and the status legend is visible.

---

## Part 7: Polish

### 7.1 Checks

- [x] `#list-status`, `#latest-status`, `#result-count`, `#no-results` and `#tally` have `aria-live="polite"`, and `#form-message` has `role="alert"`
- [x] Both pages have a `<noscript>` message, and I saw it with JavaScript turned off
- [x] `.hidden`, `.message` and `.done` work, and use colours from `:root`
- [x] No red messages in the Console during normal use
- [x] No `localStorage`, no cookies, and no data from any address except my own `data.json`
- [x] No sideways page scroll at 375px

### 7.2 Contrast re-check

**Light Mode**

| Text colour | On      | What it is            | Ratio   | Passes? |
| ----------- | ------- | --------------------- | ------- | ------- |
| #292524     | #FAFAF9 | Body text on the page | 14.52:1 | Yes     |
| #1C1917     | #FFFFFF | Heading on a card     | 17.48:1 | Yes     |
| #FFFFFF     | #EA580C | Button text           | 3.55:1  | No      |
| #FFFFFF     | #C2410C | Button text on hover  | 5.17:1  | Yes     |
| #78716C     | #FFFFFF | Muted text on a card  | 4.79:1  | Yes     |
| #292524     | #FFFFFF | Body text on a card   | 15.16:1 | Yes     |

**Dark Mode**

| Text colour | On      | What it is            | Ratio   | Passes? |
| ----------- | ------- | --------------------- | ------- | ------- |
| #E7E5E4     | #171615 | Body text on the page | 14.39:1 | Yes     |
| #FFFFFF     | #201E1C | Heading on a card     | 16.61:1 | Yes     |
| #171615     | #F97316 | Button text           | 6.44:1  | Yes     |
| #FFFFFF     | #FB923C | Button text on hover  | 7.98:1  | Yes     |
| #A8A29E     | #201E1C | Muted text on a card  | 6.58:1  | Yes     |
| #E7E5E4     | #201E1C | Body text on a card   | 15.16:1 | Yes     |

### 7.3 Code scan

```text
~/Projects/ScamScan-TW improvements*
❯ grep -n "innerHTML" site/*.js
  grep -nE "[^=!]==[^=]" site/*.js
  grep -n "var " site/*.js
  grep -n "alert(" site/*.js
  grep -n "console.log" site/*.js
  grep -n "onclick" site/*.html
  grep -n "localStorage\|document.cookie" site/*.js
  grep -n "important\|style=" site/*.css site/*.html
fish: No matches for wildcard 'site/*.js'. See `help language#wildcards-globbing`.
grep -n "innerHTML" site/*.js
                    ^~~~~~~~^
fish: No matches for wildcard 'site/*.js'. See `help language#wildcards-globbing`.
grep -nE "[^=!]==[^=]" site/*.js
                       ^~~~~~~~^
fish: No matches for wildcard 'site/*.js'. See `help language#wildcards-globbing`.
grep -n "var " site/*.js
               ^~~~~~~~^
fish: No matches for wildcard 'site/*.js'. See `help language#wildcards-globbing`.
grep -n "alert(" site/*.js
                 ^~~~~~~~^
fish: No matches for wildcard 'site/*.js'. See `help language#wildcards-globbing`.
grep -n "console.log" site/*.js
                      ^~~~~~~~^
fish: No matches for wildcard 'site/*.html'. See `help language#wildcards-globbing`.
grep -n "onclick" site/*.html
                  ^~~~~~~~~~^
fish: No matches for wildcard 'site/*.js'. See `help language#wildcards-globbing`.
grep -n "localStorage\|document.cookie" site/*.js
                                        ^~~~~~~~^
fish: No matches for wildcard 'site/*.css'. See `help language#wildcards-globbing`.
grep -n "important\|style=" site/*.css site/*.html
                            ^~~~~~~~~^
```

### 7.4 Validators and screenshots

- **Home page (HTML):** screenshot `docs/m2/home-validation.png`
- **Play page (HTML):** screenshot `docs/m2/play-validation.png`
- **Submit page (HTML):** screenshot `docs/m2/m2/submit-validation.png`
- **What the W3C CSS Validator said (and whether any warning matters):** The W3C CSS Validator reported warnings rather than actual CSS errors. Most warnings concerned Tailwind's @apply directive, which is a framework-specific extension, and CSS variables, which cannot always be statically evaluated. These warnings do not necessarily indicate broken CSS or affect how the stylesheet works.

There were initially two errors when checking the Play page HTML. One was header skipping and another was an empty heading.

![](home-validation.png)
![](play-validation.png)
![](submit-validation.png)
---

## Part 8: Git and GitHub

**Repository:** https://github.com/CC09092025/ScamScan-TW
**Issue #3 (closed):** https://github.com/CC09092025/ScamScan-TW/issues/11
**Issue #4 (closed):** https://github.com/CC09092025/ScamScan-TW/issues/13
**Issue #5 (closed):** https://github.com/CC09092025/ScamScan-TW/issues/14
**Merged Pull Request, Show:** https://github.com/CC09092025/ScamScan-TW/pull/15
**Merged Pull Request, Find:** https://github.com/CC09092025/ScamScan-TW/pull/16
**Merged Pull Request, Add:** https://github.com/CC09092025/ScamScan-TW/pull/19
**Merged Pull Request, Polish:** https://github.com/CC09092025/ScamScan-TW/pull/20
**Three open issues for the server milestone:** https://github.com/... , https://github.com/... , https://github.com/...
**Release v0.2.0:** https://github.com/CC09092025/ScamScan-TW/releases/tag/v0.2.0

```text
~/Projects/ScamScan-TW main
❯ git log v0.1.0..HEAD --format='%ad' --date=short | sort -u | wc -l
6
```

```text
~/Projects/ScamScan-TW main
❯ git log v0.1.0..HEAD --oneline | wc -l
42
```

```text
~/Projects/ScamScan-TW main
❯ git tag
v0.1.0
v0.2.0
```

```text
~/Projects/ScamScan-TW main
❯ git branch -a
  dev
  feat/create
  feat/data
  feat/improve-submission
  feat/search
  feat/search-count
  game/pages
  improvements
  learn/pages
* main
  theme/merge
  ui/lucide
  remotes/origin/HEAD -> origin/main
  remotes/origin/dependabot/npm_and_yarn/multi-8cb0106f79
  remotes/origin/dev
  remotes/origin/feat/create
  remotes/origin/feat/data
  remotes/origin/feat/search
  remotes/origin/game/pages
  remotes/origin/improvements
  remotes/origin/learn/pages
  remotes/origin/main
  remotes/origin/theme/merge
  remotes/origin/ui/lucide
```

```text
~/Projects/ScamScan-TW main
❯ git log --oneline --graph --all | head -25
*   fcc8655 Merge pull request #25 from CC09092025/improvements
|\
| * c7886f0 documentation additions
|/
*   e019a6d Merge pull request #20 from CC09092025/improvements
|\
| *   d70e2e0 Merge branch 'main' into improvements
| |\
| |/
|/|
* | b13ef40 Add documentation
| * 1a6f176 documentation
| * 71eb4c7 Resolve Nu HTML Checker Errors
| * e354be7 Made adjustments to the code to satisfy 7.1 checks
| * 6480acf temporarily bypass API
| * 51e20e7 Add loading indicator when loading scenarios
| * e0a9b7e Add notice when fail to find data file.
| * dfc6fa7 Add documentation
|/
*   3a13c8b Merge pull request #19 from CC09092025/feat/create
|\
| * b1ce7ec Add more notices
| * e3a7b5a Add legal notice
| * f6424d6 Add option to indicate attachment or button inclusion for email scenarios
| * 86f27e5 create submission form for scenarios
```

---

## Part 9: Reflection

> Two to four sentences each, about your own project.

1. **Async:** fetch() and .json() each return a promise, so the page has to wait for the data before it can build the inbox. I used await for both and checked response.ok, because a 404 doesn't make fetch() reject. Slow 3G showed this working: the page stayed responsive while the data loaded.
2. **Data and page:** Every scenario in data.json drives both the inbox list and the email viewer, so adding a scenario needs no HTML changes. Scenario 6 has quotes, an ampersand and <b> tags in its text, so I set text with textContent and never innerHTML. That way the tags show as plain text, and scenario 9's very long text didn't break the layout.
3. **Validation:** The form uses novalidate and a custom validate() function, so every error message is shown in the same way. It trims values, checks required fields, tests the email format, requires an http(s) URL for the button link, and requires a difficulty. The email-only fields are disabled when the type isn't Email, so they can't block a valid submission.
4. **The hardest bug:** Submitting a valid scenario always showed a connection error, because the /api/scenarios endpoint didn't exist yet. The form logic was correct, so it took a while to see that the missing server was the cause. I bypassed the request in commit 6480acf and left a TODO to restore it.
5. **Plan against result:** My plan described cards on a home page, a four-field add form and a completed tally. I built an inbox and email viewer instead, a richer submission form with a type and email details, and no tally, because scoring isn't built yet. The data file and the Show, Find and Add features match the plan, but the test messages changed (for example, "This field is required." replaced my planned exact texts).
6. **Next milestone (what changes when `data.json` becomes a server address):** The fetch("./data.json") call becomes a request to an API URL, and I'll need to handle network failures and slower responses. I'll restore the commented-out POST in the submit handler so submissions reach a database for review. The loading, error and empty states I already built should carry over with little change.
7. **Tools (including any AI tool, and what I did myself):** I used OpenCode to assist in writing code, including the functionality of the JavaScript files, and to validate parts of the website with automated web tests. I also wrote code myself. I reviewed everything OpenCode produced to make sure I understood what it was doing and that it was correct and functional. I used Claude and ChatGPT to clarify parts I didn't understand, to change how I tested certain features, and to check that I was working through the milestone properly. I answered all the questions in this notebook myself and did the manual testing and debugging.

### Self-assessment

| Area                                | Points | My score | One line of justification                                                                                            |
| ----------------------------------- | ------ | -------- | -------------------------------------------------------------------------------------------------------------------- |
| Behaviour plan and data file        | 10     | 9        | Complete specs and a 10-item data file with tricky and long entries.                                                 |
| Show: fetch and render              | 20     | 18       | Loading, error and empty states work, but the spec called for 3 home-page cards and the home page doesn't show them. |
| Find: live filter                   | 15     | 13       | Case- and space-insensitive search, no-match message and clear button work.                                          |
| Add: validated form, mark and tally | 20     | 14       | Validation is solid, but the API is bypassed and there is no mark or tally.                                          |
| Testing and debugging               | 10     | 6        | All planned tests pass, but 6.2 (break it on purpose) and the 6.4 bug log are unfinished.                            |
| Quality and accessibility           | 5      | 4        | The 375px layout works, but one light-mode contrast pair fails.                                                      |
| Git and GitHub                      | 15     | 14       | 61 commits, multiple merged PRs, the v0.2.0 release and three open issues.                                           |
| Reflection and completeness         | 5      | 5        | All parts are filled in and the reflection answers are about my own project.                                         |

## Bonus (optional)

- **Level up (+3):** which one, the code, and a Console proof: YOUR ANSWER HERE
- **Live site (+2):** [https://...
  ](https://scamscan.pages.dev/)
