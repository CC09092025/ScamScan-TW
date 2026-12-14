// Block components for website (fake page) scenarios.
//
// A scenario's `page.blocks` array is rendered by these components into
// #website-blocks inside play/websites/index.html. Every component builds
// DOM with textContent only (never HTML parsing), so scenario data can never
// inject markup or scripts.
//
// Selectable parts follow the selector's data-email-part convention:
//   title                  - the page <h2> title
//   url                    - the address-bar URL
//   block-N                - a whole block (heading, button, link, image,
//                            form, modal button area)
//   block-N-sM             - sentence M of block N (text, alert, modal body)
//   block-N-button         - a modal's button
//
// Supported block types:
//   { type: "heading", level?: 2 | 3, text }
//   { type: "text",    sentences: [string] }         // or { text }
//   { type: "alert",   sentences: [string] }         // or { text }
//   { type: "button",  label, url?, phone?, tone? }  // tone: primary | danger | inverse | play
//   { type: "link",    label, url }
//   { type: "image",   src, alt, caption? }
//   { type: "form",    title?, fields: [{ label, placeholder?, inputType? }], submitLabel? }
//   { type: "modal",   title?, sentences: [string], buttonLabel? }  // or { text }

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

function markPart(element, part) {
  element.dataset.emailPart = part;
  return element;
}

// Data authors may give sentence-based blocks a single `text` string;
// treat it as one sentence.
function sentencesOf(block) {
  if (Array.isArray(block?.sentences)) {
    return block.sentences;
  }

  return typeof block?.text === "string" ? [block.text] : [];
}

// Render sentences as individually selectable spans joined by spaces.
function renderSentences(block, blockNumber) {
  const paragraph = createElement("p");

  sentencesOf(block).forEach((sentence, index) => {
    if (index > 0) {
      paragraph.append(document.createTextNode(" "));
    }

    const span = createElement("span", undefined, sentence ?? "");
    span.dataset.emailPart = `block-${blockNumber}-s${index + 1}`;
    paragraph.append(span);
  });

  return paragraph;
}

function renderHeading(block, blockNumber) {
  const level = block.level === 3 ? "h3" : "h2";
  const className =
    level === "h2"
      ? "text-lg font-semibold sm:text-xl"
      : "text-base font-semibold";
  const heading = createElement(level, className, block.text ?? "");

  return markPart(heading, `block-${blockNumber}`);
}

function renderText(block, blockNumber) {
  return renderSentences(block, blockNumber);
}

function renderAlert(block, blockNumber) {
  const alert = createElement(
    "div",
    "border-danger-border bg-danger-soft text-danger rounded-card border px-4 py-3",
  );
  alert.append(renderSentences(block, blockNumber));

  return alert;
}

const BUTTON_TONES = {
  danger: "btn-danger",
  inverse: "btn-inverse",
  play: "border-play-border bg-play-soft text-play-text hover:bg-play-tint border",
  primary: "btn-primary",
};

function renderButton(block, blockNumber) {
  const wrapper = createElement("div", "space-y-2");

  const button = createElement(
    "button",
    `${BUTTON_TONES[block.tone] ?? BUTTON_TONES.primary} rounded-control px-5 py-3 text-sm font-medium`,
    block.label ?? "",
  );
  button.type = "button";
  markPart(button, `block-${blockNumber}`);

  wrapper.append(button);

  const detail = block.phone ?? block.url;
  if (detail) {
    wrapper.append(createElement("p", "text-muted text-sm break-all", detail));
  }

  return wrapper;
}

function renderLink(block, blockNumber) {
  const paragraph = createElement("p");

  const label = createElement(
    "span",
    "text-accent font-medium underline underline-offset-2",
    block.label ?? "",
  );
  markPart(label, `block-${blockNumber}`);

  paragraph.append(label);

  if (block.url) {
    paragraph.append(
      document.createTextNode(" "),
      createElement("span", "text-muted break-all", `(${block.url})`),
    );
  }

  return paragraph;
}

function safeImageSrc(src) {
  if (typeof src !== "string") {
    return null;
  }

  const trimmed = src.trim();

  return /^(https?:\/\/|\/|\.\/|\.\.\/|data:image\/)/i.test(trimmed)
    ? trimmed
    : null;
}

function renderImage(block, blockNumber) {
  const figure = createElement("figure", "space-y-2");
  markPart(figure, `block-${blockNumber}`);

  const src = safeImageSrc(block.src);

  if (src) {
    const image = document.createElement("img");
    image.src = src;
    image.alt = block.alt ?? "";
    image.className =
      "rounded-card border-border max-h-64 w-full border object-contain";
    image.loading = "lazy";
    figure.append(image);
  } else {
    figure.append(
      createElement(
        "div",
        "border-border bg-surface-muted text-muted rounded-card border p-6 text-center text-sm",
        block.alt ? `Image: ${block.alt}` : "Image unavailable",
      ),
    );
  }

  if (block.caption) {
    figure.append(
      createElement("figcaption", "text-muted text-xs", block.caption),
    );
  }

  return figure;
}

const FORM_INPUT_TYPES = new Set([
  "date",
  "email",
  "number",
  "password",
  "search",
  "tel",
  "text",
  "url",
]);

function renderForm(block, blockNumber) {
  const form = createElement(
    "div",
    "border-border bg-surface-muted space-y-4 rounded-card border p-4 sm:p-5",
  );
  markPart(form, `block-${blockNumber}`);

  if (block.title) {
    form.append(createElement("p", "font-semibold", block.title));
  }

  const fields = Array.isArray(block.fields) ? block.fields : [];

  fields.forEach((field) => {
    const fieldWrapper = createElement("div", "space-y-2");
    fieldWrapper.append(
      createElement(
        "span",
        "text-text block text-sm font-medium",
        field?.label ?? "",
      ),
    );

    const input = document.createElement("input");
    input.type = FORM_INPUT_TYPES.has(field?.inputType)
      ? field.inputType
      : "text";
    input.placeholder = field?.placeholder ?? "";
    input.disabled = true;
    input.className =
      "border-border bg-surface text-text rounded-control w-full border px-4 py-3 text-sm outline-none";

    fieldWrapper.append(input);
    form.append(fieldWrapper);
  });

  const submit = createElement(
    "button",
    "btn-primary rounded-control px-5 py-3 text-sm font-medium",
    block.submitLabel ?? "Submit",
  );
  submit.type = "button";
  submit.disabled = true;
  form.append(submit);

  return form;
}

function renderModal(block, blockNumber) {
  const overlay = createElement(
    "div",
    "border-danger-border bg-danger-soft rounded-card border p-6 text-center shadow-sm sm:p-8",
  );

  if (block.title) {
    const title = createElement("p", "text-lg font-semibold", block.title);
    markPart(title, `block-${blockNumber}`);
    overlay.append(title);
  }

  const body = renderSentences(block, blockNumber);
  body.className = "mx-auto mt-3 max-w-md";

  const button = createElement(
    "button",
    "btn-danger rounded-control mt-5 px-5 py-3 text-sm font-medium",
    block.buttonLabel ?? "OK",
  );
  button.type = "button";
  markPart(button, `block-${blockNumber}-button`);

  overlay.append(body, button);

  return overlay;
}

const BLOCK_COMPONENTS = {
  alert: renderAlert,
  button: renderButton,
  form: renderForm,
  heading: renderHeading,
  image: renderImage,
  link: renderLink,
  modal: renderModal,
  text: renderText,
};

export const WEBSITE_BLOCK_TYPES = Object.keys(BLOCK_COMPONENTS);

// Render one block. Unknown types degrade to a visible placeholder so data
// mistakes are obvious during development instead of silently vanishing.
export function renderWebsiteBlock(block, index = 0) {
  const blockNumber = index + 1;
  const component = BLOCK_COMPONENTS[block?.type];

  if (!component) {
    return createElement(
      "p",
      "border-border bg-surface-muted text-muted rounded-card border border-dashed p-4 text-sm",
      `Unsupported block type: ${block?.type ?? "(none)"}`,
    );
  }

  return component(block, blockNumber);
}

export function renderWebsiteBlocks(blocks) {
  const fragment = document.createDocumentFragment();
  const list = Array.isArray(blocks) ? blocks : [];

  list.forEach((block, index) => {
    fragment.append(renderWebsiteBlock(block, index));
  });

  return fragment;
}

// Populate the mock-browser page (address bar, title, blocks) from a
// scenario's `page` object: { url, title, blocks }.
export function renderWebsitePage(page) {
  const urlElement = document.getElementById("website-url");
  const titleElement = document.getElementById("website-page-title");
  const blocksElement = document.getElementById("website-blocks");

  if (urlElement) {
    urlElement.textContent = page?.url ?? "";
    markPart(urlElement, "url");
  }

  if (titleElement) {
    titleElement.textContent = page?.title ?? "";
    markPart(titleElement, "title");
  }

  if (blocksElement) {
    blocksElement.replaceChildren(renderWebsiteBlocks(page?.blocks));
  }
}
