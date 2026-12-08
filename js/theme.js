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

// Follow the operating system preference; the toggle lasts for this page view.
setTheme(window.matchMedia("(prefers-color-scheme: dark)").matches);

// Attach event listener after header loads
document.addEventListener("headerLoaded", () => {
  const themeButton = document.querySelector("#theme-toggle");

  syncThemeToggle();

  themeButton?.addEventListener("click", () => {
    const isDark = !document.documentElement.classList.contains("dark");
    setTheme(isDark);
    syncThemeToggle();
  });
});
