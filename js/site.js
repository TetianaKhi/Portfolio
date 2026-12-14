/* =========================================================
   SITE.JS — runs on every page.
     1. Builds the case study rows and filter buttons on Home
     2. Builds the "previous / next" links on case study pages
     3. Puts the current year in the footer
   You should not need to edit this file. Your case studies
   are listed in content/projects.js.
   ========================================================= */

(function () {
  // Pages inside the "work" folder set data-root="../" on <body>
  // so links and images still point to the right place.
  const root = document.body.dataset.root || "";
  const projects = typeof PROJECTS !== "undefined" ? PROJECTS : [];

  /* ---------- 1. Home page: case study rows ---------- */
  const list = document.querySelector("[data-projects]");
  const filterBar = document.querySelector("[data-filters]");
  const status = document.querySelector("[data-filter-status]");

  function thumbnail(project) {
    if (project.image) {
      return `<img src="${root + project.image}" alt="${project.imageAlt}">`;
    }
    return `<div class="placeholder" role="img" aria-label="Placeholder for ${project.imageLabel}">
              <span>${project.imageLabel}</span>
            </div>`;
  }

  function row(project) {
    return `
      <li class="project">
        <div class="media" style="margin:0">${thumbnail(project)}</div>
        <div>
          <p class="project__sector">${project.sectors.join(", ")}</p>
          <h3><a href="${root + project.url}">${project.title}</a></h3>
          <p>${project.summary}</p>
          <p class="project__result">${project.result}</p>
          <ul class="tags" aria-label="Tools used">
            ${project.tags.map((tag) => `<li>${tag}</li>`).join("")}
          </ul>
        </div>
      </li>`;
  }

  function showProjects(sector) {
    const shown = projects.filter((p) => sector === "All" || p.sectors.includes(sector));
    list.innerHTML = shown.map(row).join("");
    if (status) {
      status.textContent = `Showing ${shown.length} of ${projects.length} case studies`;
    }
  }

  if (list) {
    showProjects("All");

    // One filter button per sector found in projects.js, plus "All".
    const sectors = ["All", ...new Set(projects.flatMap((p) => p.sectors))];
    if (filterBar && sectors.length > 2) {
      filterBar.innerHTML = sectors
        .map((s) => `<button type="button" aria-pressed="${s === "All"}">${s}</button>`)
        .join("");
      filterBar.addEventListener("click", (event) => {
        const button = event.target.closest("button");
        if (!button) return;
        filterBar.querySelectorAll("button").forEach((b) => b.setAttribute("aria-pressed", b === button));
        showProjects(button.textContent);
      });
    }
  }

  /* ---------- 2. Case study pages: previous / next ---------- */
  const pager = document.querySelector("[data-pager]");
  if (pager) {
    const fileName = (path) => path.split("/").pop();
    const here = fileName(window.location.pathname);
    const index = projects.findIndex((p) => fileName(p.url) === here);

    if (index === -1 || projects.length < 2) {
      pager.innerHTML = `<a href="${root}index.html#work"><span>Back to</span>All case studies</a>`;
    } else {
      const prev = projects[(index - 1 + projects.length) % projects.length];
      const next = projects[(index + 1) % projects.length];
      pager.innerHTML = `
        <a href="${root + prev.url}"><span>Previous case study</span>${prev.title}</a>
        <a class="pager__next" href="${root + next.url}"><span>Next case study</span>${next.title}</a>`;
    }
  }

  /* ---------- 3. Footer year ---------- */
  document.querySelectorAll("[data-year]").forEach((el) => {
    el.textContent = new Date().getFullYear();
  });
})();
