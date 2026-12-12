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
