// 🤖 Busy state for forms that leave the site (request-an-invite posts to
// home, which hands off to Correomona — a round trip of a second or two).
// Without this the button looks dead and people tap it again. The form
// still works with scripts off; this only adds the spinner.
for (const form of document.querySelectorAll("form[data-busy]")) {
  form.addEventListener("submit", () => {
    const btn = form.querySelector('button[type="submit"]');
    if (!btn || btn.classList.contains("is-busy")) return;
    btn.classList.add("is-busy");
    btn.setAttribute("aria-busy", "true");
    // Set after the submit has been captured, so the post still goes.
    setTimeout(() => { btn.disabled = true; }, 0);
  });
}
// Back-forward cache: coming back to the page must not leave it spinning.
addEventListener("pageshow", () => {
  for (const btn of document.querySelectorAll("form[data-busy] .is-busy")) {
    btn.classList.remove("is-busy");
    btn.removeAttribute("aria-busy");
    btn.disabled = false;
  }
});
