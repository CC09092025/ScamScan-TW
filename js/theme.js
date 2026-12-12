const THEME_STORAGE_KEY = "scamscan-theme";

function getStoredTheme() {
  try {
    return localStorage.getItem(THEME_STORAGE_KEY);
  } catch {
    return null;
  }
}

function storeTheme(isDark) {
  try {
    localStorage.setItem(THEME_STORAGE_KEY, isDark ? "dark" : "light");
  } catch {
    // Storage unavailable (e.g. blocked cookies); theme still toggles
    // for this page view.
  }
}

function setTheme(isDark) {
  document.documentElement.classList.toggle("dark", isDark);
}

function syncThemeToggle() {
  const themeButton = document.querySelector("#theme-toggle");

  if (!themeButton) return;

  const isDark = document.documentElement.classList.contains("dark");
  const label = isDark ? "Switch to light mode" : "Switch to dark mode";

  themeButton.setAttribute("aria-label", label);
  themeButton.setAttribute("title", label);
}

// A previously stored choice wins; otherwise follow the operating
// system preference.
const storedTheme = getStoredTheme();
setTheme(
  storedTheme
    ? storedTheme === "dark"
    : window.matchMedia("(prefers-color-scheme: dark)").matches,
);

function attachThemeToggle() {
  const themeButton = document.querySelector("#theme-toggle");

  if (!themeButton || themeButton.dataset.themeToggleAttached) return;
  themeButton.dataset.themeToggleAttached = "true";

  syncThemeToggle();

  themeButton.addEventListener("click", () => {
    const isDark = !document.documentElement.classList.contains("dark");
    setTheme(isDark);
    storeTheme(isDark);
    syncThemeToggle();
  });
}

// Attach after the header loads, or immediately if it already has
// (the headerLoaded event may have fired before this module ran).
document.addEventListener("headerLoaded", attachThemeToggle);
attachThemeToggle();
