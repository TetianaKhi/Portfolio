/* =========================================================
   DISPLAY.JS — the "Display settings" button in the header.
   Lets visitors choose dark mode, larger text and wider
   spacing. Their choice is remembered on every page.

   This file loads in the <head> of each page so the saved
   settings apply before the page is drawn (no flash).
   To change the options offered, edit GROUPS below.
   ========================================================= */

(function () {
  const root = document.documentElement;
  const STORAGE_KEY = "displaySettings";

  // Each group becomes a set of radio buttons.
  // name = the attribute set on <html>, e.g. data-theme="dark" (styled in the CSS).
  const GROUPS = [
    { name: "theme",   label: "Colours",   options: [["light", "Light"], ["dark", "Dark"]] },
    { name: "text",    label: "Text size", options: [["standard", "Standard"], ["large", "Large"], ["larger", "Largest"]] },
    { name: "spacing", label: "Spacing",   options: [["standard", "Standard"], ["wide", "Wider"]] },
  ];

  // Start from the first option of each group, then load anything saved.
  const settings = {};
  GROUPS.forEach((group) => { settings[group.name] = group.options[0][0]; });
  try {
    Object.assign(settings, JSON.parse(localStorage.getItem(STORAGE_KEY) || "{}"));
  } catch (e) { /* private browsing: just use the defaults */ }

  function apply() {
    GROUPS.forEach((group) => { root.dataset[group.name] = settings[group.name]; });
  }
  apply();

  // Once the page has loaded, add the button and panel to the header.
  document.addEventListener("DOMContentLoaded", () => {
    const header = document.querySelector(".site-header__inner");
    if (!header) return;

    const wrapper = document.createElement("div");
    wrapper.className = "display";
    wrapper.innerHTML = `
      <button type="button" class="display__toggle" aria-expanded="false" aria-controls="display-panel">Display settings</button>
      <div class="display__panel" id="display-panel" hidden>
        ${GROUPS.map((group) => `
          <fieldset>
            <legend>${group.label}</legend>
            <div class="display__options">
              ${group.options.map(([value, label]) => `
                <label><input type="radio" name="display-${group.name}" value="${value}"
                  ${settings[group.name] === value ? "checked" : ""}> ${label}</label>`).join("")}
            </div>
          </fieldset>`).join("")}
        <button type="button" class="display__close">Close</button>
      </div>`;
    header.appendChild(wrapper);

    const toggle = wrapper.querySelector(".display__toggle");
    const panel = wrapper.querySelector(".display__panel");

    function setOpen(open) {
      panel.hidden = !open;
      toggle.setAttribute("aria-expanded", open);
    }

    toggle.addEventListener("click", () => setOpen(panel.hidden));
    wrapper.querySelector(".display__close").addEventListener("click", () => { setOpen(false); toggle.focus(); });

    // Escape closes the panel and returns focus to the button.
    wrapper.addEventListener("keydown", (event) => {
      if (event.key === "Escape" && !panel.hidden) { setOpen(false); toggle.focus(); }
    });
    // Clicking anywhere else closes it too.
    document.addEventListener("click", (event) => {
      if (!wrapper.contains(event.target)) setOpen(false);
    });

    // A radio button was chosen: apply it straight away and save it.
    panel.addEventListener("change", (event) => {
      const name = event.target.name.replace("display-", "");
      settings[name] = event.target.value;
      apply();
      try { localStorage.setItem(STORAGE_KEY, JSON.stringify(settings)); } catch (e) { /* ignore */ }
      window.dispatchEvent(new Event("resize"));   // lets the journey map re-measure
    });
  });
})();
