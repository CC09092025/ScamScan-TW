import {
  Apple,
  BookOpen,
  BriefcaseBusiness,
  ChartNoAxesCombined,
  CircleExclamationPoint,
  Construction,
  createIcons,
  Gamepad2,
  Grid2x2,
  Info,
  Lightbulb,
  Mail,
  Menu,
  MessageSquareDot,
  Moon,
  Phone,
  QrCode,
  Search,
  Shield,
  ShieldCheck,
  ShoppingCart,
  Smartphone,
  Sun,
  Terminal,
  ThumbsUp,
  TriangleExclamationPoint,
  X,
} from "lucide";

import { refreshAuthNav } from "./auth-nav.js";

const lucideIcons = {
  Apple,
  BookOpen,
  BriefcaseBusiness,
  ChartNoAxesCombined,
  CircleExclamationPoint,
  Construction,
  Gamepad2,
  Grid2x2,
  Info,
  Lightbulb,
  Mail,
  Menu,
  MessageSquareDot,
  Moon,
  Phone,
  QrCode,
  Search,
  Shield,
  ShieldCheck,
  ShoppingCart,
  Smartphone,
  Sun,
  Terminal,
  ThumbsUp,
  TriangleExclamationPoint,
  X,
};

async function loadComponent(selector, file) {
  const element = document.querySelector(selector);

  if (!element) return;

  const response = await fetch(file);

  if (!response.ok) {
    console.error(`Failed to load ${file}: ${response.status}`);
    return;
  }

  const html = await response.text();
  const parsed = new DOMParser().parseFromString(html, "text/html");
  element.replaceChildren(...parsed.body.childNodes);

  // Initialize Lucide icons
  createIcons({ icons: lucideIcons });

  if (selector === "#header") {
    setActiveNavLink(element);
    setupMobileMenu(element);
    refreshAuthNav();
    document.dispatchEvent(new Event("headerLoaded"));
  }
}

function setActiveNavLink(headerElement) {
  const currentPath = window.location.pathname.replace(/\/index\.html$/, "/");
  const navLinks = headerElement.querySelectorAll("nav a, ul a");

  navLinks.forEach((link) => {
    const href = link.getAttribute("href");
    if (!href || !href.startsWith("/")) return;

    const linkPath = href.replace(/\/index\.html$/, "/");
    const isHome = linkPath === "/";
    const isActive = isHome
      ? currentPath === "/"
      : currentPath === linkPath || currentPath.startsWith(linkPath);

    if (isActive) {
      link.classList.add("active");
      link.setAttribute("aria-current", "page");
    }
  });
}

// Wire up the small-screen hamburger toggle in the header. The desktop
// nav is plain CSS (hidden below md); this only shows/hides the mobile
// panel and keeps its button state in sync.
function setupMobileMenu(headerElement) {
  const toggle = headerElement.querySelector("#mobile-menu-toggle");
  const menu = headerElement.querySelector("#mobile-menu");
  const openIcon = headerElement.querySelector("#menu-icon-open");
  const closeIcon = headerElement.querySelector("#menu-icon-close");

  if (!toggle || !menu) return;

  const isOpen = () => toggle.getAttribute("aria-expanded") === "true";

  function setOpen(open) {
    menu.classList.toggle("hidden", !open);
    toggle.setAttribute("aria-expanded", String(open));
    toggle.setAttribute("aria-label", open ? "Close menu" : "Open menu");
    toggle.title = toggle.getAttribute("aria-label");
    openIcon?.classList.toggle("hidden", open);
    closeIcon?.classList.toggle("hidden", !open);
  }

  toggle.addEventListener("click", () => setOpen(!isOpen()));

  // Following a link navigates away anyway; close so state stays honest
  // if the page is restored from the back/forward cache.
  menu.addEventListener("click", (event) => {
    if (event.target.closest("a")) setOpen(false);
  });

  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && isOpen()) {
      setOpen(false);
      toggle.focus();
    }
  });

  // Resizing up to the desktop nav resets the toggle.
  window
    .matchMedia("(min-width: 768px)")
    .addEventListener("change", (event) => {
      if (event.matches) setOpen(false);
    });
}

loadComponent("#header", "/components/header.html");
loadComponent("#footer", "/components/footer.html");
