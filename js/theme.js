function setTheme(isDark) {
  document.documentElement.classList.toggle("dark", isDark);
}

// Follow the operating system preference; the toggle lasts for this page view.
setTheme(window.matchMedia("(prefers-color-scheme: dark)").matches);

// Attach event listener after header loads
document.addEventListener("headerLoaded", () => {
  const themeButton = document.querySelector("#theme-toggle");

  themeButton?.addEventListener("click", () => {
    const isDark = !document.documentElement.classList.contains("dark");
    setTheme(isDark);
  });
});
