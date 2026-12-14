# Portfolio project guide

Read this before changing anything. `README.md` is the owner's how-to-edit guide; keep it up to date when you add or change a feature.

## What this is

An interactive case-study portfolio for Tetiana Khinevych, a Learning Experience Designer applying for senior Learning Designer/Developer roles in Brisbane (government, education, health, infrastructure). It will be hosted on GitHub Pages.

The site is designed like a learning experience: each case study walks a hiring manager from the problem to the measured outcome, with interactions that demonstrate learning design skill.

## The owner

- New to coding, knows basic HTML and CSS. Explain choices in plain language, without jargon.
- Edits the text herself, so the code must stay readable and well commented.
- Real content is not written yet. Pages hold placeholders until she replaces them.

## Hard rules

- **Plain HTML, CSS and a little JavaScript only.** No frameworks, no build tools, no npm, no bundlers. Every page must work by double-clicking the file.
- **WCAG 2.1 AA.** Every interaction works with a keyboard and a screen reader, nothing depends on hover or colour alone, motion respects `prefers-reduced-motion`, and layouts reflow to 320px. Check contrast (4.5:1 for text) whenever colours change, in both light and dark mode.
- **Content stays separate from design.** Words live in the HTML between `<!-- EDIT BELOW -->` and `<!-- STOP EDITING -->`. Visual design lives in `css/`. Colours, fonts and spacing live in `css/tokens.css`.
- **Adding or removing a case study must stay a two-step job:** copy `work/_template.html`, and add or delete one block in `content/projects.js`.
- **No private details in the repository.** Organisations are named only when they have agreed to it (the owner has confirmed this for the current three case studies). No names or photos of staff, students or schools, and no internal links. This file is published with the site, so keep it free of anything personal.

## Placeholder conventions

- Text: square brackets saying what goes there and how long, e.g. `[Outcome: 1–2 key results with numbers]`.
- Images, video, animation: a `<div class="placeholder" role="img" aria-label="Placeholder for ...">` grey box labelled with the asset needed, e.g. `Screenshot: course home page`.
- Never invent real-sounding content, results or testimonials. Keep placeholders until the owner supplies the real thing.

## Structure

- `index.html`, `about.html`, `contact.html`, `accessibility.html`: top-level pages.
- `work/case-study-1.html` (and 2, 3): case studies. `work/_template.html` is the master copy.
- `content/projects.js`: the list of case studies. It builds the home page rows, the sector filter and the previous/next links.
- `css/tokens.css` (look, including dark mode), `base.css`, `layout.css`, `components.css`.
- `js/display.js` (display settings, loaded in each page's `<head>`), `js/site.js` (home rows, pager, footer year), `js/interactions.js` (case study interactions).
- `work/samples/connections-map.html`: a self-contained sample of the second case study's tool, with placeholder text only. It has its own inline styles and script, and must never contain the client's wording, branding or graphics.
- `assets/files/resume.pdf` is the owner's résumé (a tagged, accessible PDF with no phone number; keep it that way when replacing it). `assets/images/` has one folder per case study.
- `_versions/v1-jacaranda/`: an old snapshot of the first visual style. The owner is not using it. Ignore it: do not update, fix or refer to it. GitHub Pages does not publish files or folders that start with an underscore, which is intended for this folder and for `_template.html`.

## Things that must stay in sync

- **The header and footer are repeated in every HTML file.** A change to one must be made in all eight pages, including `work/_template.html`.
- **The three case studies are copies of the template.** A structural change goes into `_template.html` and each `case-study-N.html`. Do not overwrite text the owner has already replaced.
- Pages in `work/` use `../` paths and `<body data-root="../">`. Top-level pages use `data-root=""`.

## Case study structure

Six sections in this order: Problem, Audience, My role, Process, Design decisions, Outcome. Each starts with an "In short" line that always shows. Longer content sits in `<div class="detail">`, which is hidden in Quick read mode.

## Interactions already built

Each one runs only if its HTML is on the page, and each HTML block has a comment explaining how to edit or delete it.

1. Quick read / Full story switch (remembered between pages). In Quick read, the script adds a "Read the full story" button to each section, which opens that section only
2. Journey map (sticky numbered steps that track scrolling)
3. "What would you do?" checkpoint (scenario question with feedback)
4. Before/after slider (a native range input over two images)
5. Annotated screenshot (numbered markers matched to a visible list of notes)
6. Try-it activity (order items with Move up / Move down buttons, no dragging)
7. Display settings (dark mode, text size, spacing; opt-in, the site opens in light mode)
8. Sector filter on the home page
9. Step-by-step walk (`data-walk`: an ordered list of screenshots shown one at a time with Previous step / Next step buttons; without JavaScript every step shows in order). Used on the third case study only, not in the template

New interactions should follow the same approach: standard accessible patterns, native elements where possible, content that is still readable without JavaScript, and an explanatory comment above the HTML block.

## Visual style: Sketchbook

A designer's notebook. Dot-grid paper, pencil-grey text, ballpoint blue for links and buttons, yellow highlighter for emphasis, images taped in slightly crooked, hand-drawn outlines with hard shadows.

- Body text: Atkinson Hyperlegible (chosen for legibility; part of the accessibility story).
- Headings: Bricolage Grotesque.
- Handwriting (Caveat): short labels and captions only, never long text.
- Fonts load from Google Fonts with system fallbacks.
- Keep it restrained. The path and sticky-note motifs carry the personality. Avoid scroll animations on every section, autoplay, carousels and hover-only effects.

## Writing style for anything on the site

Plain language, sentence case, Australian spelling (`lang="en-AU"`), active voice. Buttons say what they do.

## Testing

There is no test suite. After a change, open the affected pages in a browser and check: the interaction works with keyboard only, no horizontal scrolling at phone width, both light and dark mode look right, and the browser console has no errors. This Mac has no Python or Node; `ruby -run -e httpd . -p 8123` serves the folder locally if a server is needed.

## Published

The site is live on GitHub Pages at `https://tetianakhi.github.io/Portfolio/` (capital P). The owner sends changes with GitHub Desktop: Commit to main, then Push origin.

## Not done yet

- The "How it was tested" list in `accessibility.html` (the owner fills this in with checks she has done).
- Dark mode contrast has been checked by eye, not measured pair by pair.
- Testing on a real phone.

## Content template

`_content-template.docx` is the owner's fill-in document for all site text. Each row has an ID that maps to one place on the site: A = site-wide, B = Home, C = About, D = Contact, E = Accessibility, CS1/CS2/CS3 = the case studies (rows run in page order, top to bottom). When she returns it filled in:

- An empty cell means keep the placeholder. `REMOVE` means delete that item from the page.
- Try-it activity items are written in the correct order; shuffle them in the HTML and set `data-order` to match.
- The "short name for the web address" row renames the case study file; update `content/projects.js` to match.
- Check each entry against its limit and tell her about any that run over instead of silently cutting.

## How case studies are written

A case study makes the designer's reasoning visible. It is not a showcase of the finished deliverable. The artefact proves something was built; the writing must show that the right thing was built.

Every case study should make these clear:

1. **The request.** What the stakeholder originally asked for.
2. **The discovery.** What analysis found, especially where the real performance problem differed from the request, or where people knew the rule but struggled to apply it.
3. **The constraints.** Time, budget, technology, access to learners, policy.
4. **The choice.** Why this approach was chosen over the alternatives, including whether a course was the right answer at all.
5. **The evaluation.** How success was, or would be, measured.
6. **The limits of the evidence.** What is known, what would have been measured, and what was not available.

Rules that follow from this:

- Title a case study by the problem it solved, not by the deliverable.
- Screenshots and interactions support the reasoning. They never replace it.
- If outcome data does not exist, say so plainly and describe the evaluation plan. Never invent or imply a result. A placeholder that asks for "results with numbers" means numbers if they were measured; otherwise the plan and its limits.
- Keep the tone plain. No elaborate technical explanation to make the work sound bigger.
- The template is generated by `_tools/build-content-template.rb`. To change its rows, edit that script and run `ruby -E UTF-8:UTF-8 _tools/build-content-template.rb`. Do not regenerate over a copy she has started filling in; check the file's modified date first.
