// Show the signed-in account in the header. Anonymous visitors keep the
// static "Log in" link that ships in components/header.html; a signed-in
// visitor gets their username and a Log out button instead.
//
// The session cookie is HttpOnly, so /api/auth/me is the only way the
// page can tell whether a session exists. Everything here is
// best-effort: if the account cannot be loaded the header is left
// exactly as it came from the server.
export async function refreshAuthNav() {
  const nav = document.getElementById("auth-nav");

  if (!nav) {
    return;
  }

  let account = null;

  try {
    const response = await fetch("/api/auth/me");

    if (response.ok) {
      account = await response.json();
    }
  } catch (error) {
    console.debug("Unable to load the signed-in account:", error);
    return;
  }

  if (!account) {
    // Keep the existing link (and its active styling) but point it back
    // to the current page after login.
    const existingLink = nav.querySelector("a[href^='/login/']");

    if (existingLink) {
      existingLink.href = logInHref();
    }

    return;
  }

  showAccount(nav, account);
}

function logInHref() {
  const next = `${window.location.pathname}${window.location.search}${window.location.hash}`;
  const params = new URLSearchParams();

  // Return the visitor to the page they came from after logging in,
  // but avoid redirect loops back to the login page itself.
  if (next.startsWith("/") && !next.startsWith("//") && !next.startsWith("/login")) {
    params.set("next", next);
  }

  const query = params.toString();
  return query ? `/login/?${query}` : "/login/";
}

function logInLink() {
  const link = document.createElement("a");
  link.href = logInHref();
  link.className = "btn-primary";
  link.textContent = "Log in";

  return link;
}

function showAccount(nav, account) {
  nav.classList.add("flex", "items-center", "gap-3");

  const username = document.createElement("a");
  username.href = "/account/";
  // Truncate long usernames so the header row cannot overflow on
  // small screens; the full name stays available via the title below.
  username.className =
    "text-text hover:text-accent min-w-0 max-w-28 truncate font-medium transition-colors sm:max-w-40";
  username.textContent = account.username;
  username.title = `Signed in as ${account.username}`;

  const logoutButton = document.createElement("button");
  logoutButton.type = "button";
  logoutButton.className = "btn-secondary max-sm:px-3";
  logoutButton.textContent = "Log out";
  logoutButton.addEventListener("click", () => {
    if (!window.confirm("Log out of your ScamScan account?")) {
      return;
    }

    logOut(nav, logoutButton);
  });

  nav.replaceChildren(username, logoutButton);
}

async function logOut(nav, button) {
  button.disabled = true;
  button.textContent = "Logging out…";

  let loggedOut = false;

  try {
    const response = await fetch("/api/auth/logout", { method: "POST" });
    loggedOut = response.ok;
  } catch (error) {
    console.debug("Unable to log out:", error);
  }

  if (loggedOut) {
    nav.replaceChildren(logInLink());
    return;
  }

  // Stay signed in and let the visitor try again.
  button.disabled = false;
  button.textContent = "Log out";
}
