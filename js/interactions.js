/* =========================================================
   INTERACTIONS.JS — the case study interactions.
     1. Quick read / Full story switch
     2. Journey map (highlights where the reader is)
     3. "What would you do?" checkpoint
     4. Before / after slider
     5. Annotated screenshot
     6. Try-it activity (put items in order)
   Each one only runs if its HTML is on the page, so you can
   delete an interaction from a case study and nothing breaks.
   ========================================================= */

(function () {
  const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* ---------- 1. Quick read / Full story ----------
     Sets data-read-mode="quick" or "full" on <html>.
     The CSS hides everything with class="detail" in quick mode.
     The choice is remembered for the next case study.          */
  const toggle = document.querySelector("[data-read-toggle]");
  if (toggle) {
    const buttons = toggle.querySelectorAll("button");
    const status = document.querySelector("[data-read-status]");

    function setMode(mode, announce) {
      document.documentElement.dataset.readMode = mode;
      buttons.forEach((b) => b.setAttribute("aria-pressed", b.dataset.mode === mode));
      try { localStorage.setItem("readMode", mode); } catch (e) { /* private browsing: ignore */ }
      if (announce && status) {
        status.textContent = mode === "quick"
          ? "Showing the quick read. Detailed content is hidden."
          : "Showing the full story.";
      }
      closeAll();                                   // section buttons start closed in either mode
      window.dispatchEvent(new Event("scroll"));   // lets the journey map re-check its position
    }

    /* "Read the full story" button under each section's In short line.
       It only shows in Quick read (see .read-more in components.css) and opens
       that one section, so readers do not have to scroll back up to the switch. */
    const openers = [];
    document.querySelectorAll(".cs-section").forEach((section) => {
      const details = section.querySelectorAll(":scope > .detail");
      if (!details.length) return;
      const heading = section.querySelector("h2");
      const button = document.createElement("button");
      button.type = "button";
      button.className = "button button--outline";
      button.setAttribute("aria-expanded", "false");
      const label = document.createElement("span");
      label.textContent = "Read the full story";
      const hidden = document.createElement("span");
      hidden.className = "visually-hidden";
      hidden.textContent = heading ? " for " + heading.textContent : "";
      button.append(label, hidden);
      const wrap = document.createElement("p");
      wrap.className = "read-more";
      wrap.appendChild(button);
      details[0].before(wrap);

      function set(open) {
        details.forEach((d) => d.classList.toggle("is-open", open));
        button.setAttribute("aria-expanded", open);
        label.textContent = open ? "Hide the full story" : "Read the full story";
      }
      button.addEventListener("click", () => {
        set(button.getAttribute("aria-expanded") !== "true");
        window.dispatchEvent(new Event("scroll"));
      });
      openers.push(() => set(false));
    });
    function closeAll() { openers.forEach((close) => close()); }

    let saved = "full";
    try { saved = localStorage.getItem("readMode") || "full"; } catch (e) { /* ignore */ }
    setMode(saved, false);

    buttons.forEach((b) => b.addEventListener("click", () => setMode(b.dataset.mode, true)));
  }

  /* ---------- 2. Journey map ----------
     Finds the section the reader has scrolled to and marks its
     link as current. Earlier steps get a tick.                  */
  const journey = document.querySelector("[data-journey]");
  if (journey) {
    const track = journey.querySelector("ol");
    const links = Array.from(journey.querySelectorAll("a"));
    const sections = links.map((a) => document.querySelector(a.getAttribute("href")));
    let current = -1;

    function update() {
      const readingLine = window.innerHeight * 0.35;
      let now = 0;
      sections.forEach((section, i) => {
        if (section && section.getBoundingClientRect().top <= readingLine) now = i;
      });
      // At the very bottom of the page, the last step is the current one.
      if (window.innerHeight + window.scrollY >= document.documentElement.scrollHeight - 4) {
        now = links.length - 1;
      }
      if (now === current) return;
      current = now;

      links.forEach((link, i) => {
        link.parentElement.classList.toggle("is-done", i < current);
        if (i === current) link.setAttribute("aria-current", "step");
        else link.removeAttribute("aria-current");
      });

      // On phones the map is a sideways-scrolling row: keep the current step in view.
      const link = links[current];
      if (track.scrollWidth > track.clientWidth) {
        track.scrollTo({
          left: link.offsetLeft - (track.clientWidth - link.offsetWidth) / 2,
          behavior: reduceMotion ? "auto" : "smooth",
        });
      }
    }

    let waiting = false;
    function onScroll() {
      if (waiting) return;
      waiting = true;
      requestAnimationFrame(() => { waiting = false; update(); });
    }
    window.addEventListener("scroll", onScroll, { passive: true });
    window.addEventListener("resize", onScroll);
    update();
  }

  /* ---------- 3. "What would you do?" checkpoint ----------
     The reader picks an option and presses the button. They
     then see feedback for their choice and what you really did. */
  document.querySelectorAll("[data-checkpoint]").forEach((checkpoint) => {
    const form = checkpoint.querySelector("form");
    const result = checkpoint.querySelector(".checkpoint__result");
    const error = checkpoint.querySelector(".checkpoint__error");
    if (!form || !result) return;

    form.addEventListener("submit", (event) => {
      event.preventDefault();
      const chosen = form.querySelector("input[type=radio]:checked");

      if (!chosen) {
        error.textContent = "Choose one of the options first.";
        return;
      }
      error.textContent = "";

      // Show only the feedback written for the option they chose.
      result.querySelectorAll("[data-feedback]").forEach((p) => {
        p.hidden = p.dataset.feedback !== chosen.value;
      });
      result.classList.add("is-visible");
      result.focus();   // moves screen readers and keyboards to the answer
    });
  });

  /* ---------- 4. Before / after slider ----------
     A normal range slider sits invisibly on top of the images,
     so dragging, tapping and the arrow keys all work.           */
  document.querySelectorAll("[data-compare]").forEach((compare) => {
    const range = compare.querySelector("input[type=range]");
    if (!range) return;

    function update() {
      compare.style.setProperty("--pos", range.value + "%");
      range.setAttribute("aria-valuetext", `${range.value}% before, ${100 - range.value}% after`);
    }
    range.addEventListener("input", update);
    update();
  });

  /* ---------- 5. Annotated screenshot ----------
     Each numbered marker is a button linked to a note below
     the image. Pressing a marker highlights its note.
     Screen readers hear the note when they reach the marker. */
  document.querySelectorAll("[data-annotated]").forEach((figure) => {
    const markers = figure.querySelectorAll(".annotated__marker");

    function select(chosen) {
      markers.forEach((marker) => {
        const on = marker === chosen;
        const note = document.getElementById(marker.getAttribute("aria-describedby"));
        marker.setAttribute("aria-pressed", on);
        if (!note) return;
        note.classList.toggle("is-active", on);
        if (on) note.scrollIntoView({ block: "nearest", behavior: reduceMotion ? "auto" : "smooth" });
      });
    }

    markers.forEach((marker) => {
      marker.setAttribute("aria-pressed", "false");
      // Pressing the same marker again switches the highlight off.
      marker.addEventListener("click", () => {
        select(marker.getAttribute("aria-pressed") === "true" ? null : marker);
      });
    });
  });

  /* ---------- 6. Try-it activity: put the items in order ----------
     Each item gets "Move up" and "Move down" buttons, so it works
     the same with a mouse, a finger, a keyboard or a screen reader.
     data-order on each <li> is its correct position.               */
  document.querySelectorAll("[data-sort-activity]").forEach((activity) => {
    const list = activity.querySelector(".activity__list");
    const status = activity.querySelector(".activity__status");
    const checkButton = activity.querySelector("[data-check]");
    if (!list || !status || !checkButton) return;

    const message = (name) => {
      const el = activity.querySelector(`[data-message="${name}"]`);
      return el ? el.textContent : "";
    };
    // Empty the status first so screen readers announce it even if the text repeats.
    function say(text) {
      status.textContent = "";
      requestAnimationFrame(() => { status.textContent = text; });
    }

    // Build the row inside each list item: text, result mark, two buttons.
    Array.from(list.children).forEach((item) => {
      const text = item.textContent.trim();
      item.innerHTML = `
        <div class="activity__row">
          <span class="activity__text"></span>
          <span class="activity__mark"></span>
          <span class="activity__buttons">
            <button type="button" data-move="-1">&uarr;</button>
            <button type="button" data-move="1">&darr;</button>
          </span>
        </div>`;
      item.querySelector(".activity__text").textContent = text;
      item.querySelector('[data-move="-1"]').setAttribute("aria-label", "Move up: " + text);
      item.querySelector('[data-move="1"]').setAttribute("aria-label", "Move down: " + text);
    });

    function clearMarks() {
      Array.from(list.children).forEach((item) => {
        item.classList.remove("is-right", "is-wrong", "just-moved");
        item.querySelector(".activity__mark").textContent = "";
      });
    }

    list.addEventListener("click", (event) => {
      const button = event.target.closest("[data-move]");
      if (!button) return;
      const item = button.closest("li");
      const items = Array.from(list.children);
      const from = items.indexOf(item);
      const to = from + Number(button.dataset.move);

      if (to < 0) { say("Already at the top."); return; }
      if (to >= items.length) { say("Already at the bottom."); return; }

      // Move the neighbour instead of this item, so keyboard focus stays on the button.
      if (to < from) list.insertBefore(items[to], item.nextSibling);
      else list.insertBefore(items[to], item);

      clearMarks();
      item.classList.add("just-moved");
      say(`Moved to position ${to + 1} of ${items.length}.`);
    });

    checkButton.addEventListener("click", () => {
      const items = Array.from(list.children);
      let right = 0;
      items.forEach((item, i) => {
        const ok = Number(item.dataset.order) === i + 1;
        if (ok) right += 1;
        item.classList.remove("just-moved");
        item.classList.toggle("is-right", ok);
        item.classList.toggle("is-wrong", !ok);
        item.querySelector(".activity__mark").textContent = ok ? "✓ Right place" : "✗ Not yet";
      });
      say(right === items.length
        ? message("success")
        : `${right} of ${items.length} are in the right place. ${message("retry")}`);
    });
  });

  /* ---------- Step-by-step walk ----------
     Shows one step of an <ol class="walk__steps"> at a time,
     with Previous and Next buttons and a "Step 2 of 5" message.
     Without JavaScript the steps simply show as a list.          */
  document.querySelectorAll("[data-walk]").forEach((walk) => {
    const steps = Array.from(walk.querySelectorAll(".walk__steps > li"));
    const prev = walk.querySelector("[data-walk-prev]");
    const next = walk.querySelector("[data-walk-next]");
    const status = walk.querySelector("[data-walk-status]");
    if (steps.length < 2 || !prev || !next) return;
    let current = 0;

    function show(i) {
      current = i;
      steps.forEach((step, n) => { step.hidden = n !== i; });
      prev.disabled = i === 0;
      next.disabled = i === steps.length - 1;
      const title = steps[i].querySelector("h4");
      if (status) status.textContent = `Step ${i + 1} of ${steps.length}` + (title ? `: ${title.textContent}` : "");
      // A disabled button cannot keep keyboard focus, so hand it to the other one.
      if (document.activeElement === prev && prev.disabled) next.focus();
      if (document.activeElement === next && next.disabled) prev.focus();
    }

    prev.addEventListener("click", () => { if (current > 0) show(current - 1); });
    next.addEventListener("click", () => { if (current < steps.length - 1) show(current + 1); });
    walk.classList.add("is-ready");
    show(0);
  });
})();
