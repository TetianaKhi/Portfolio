# How to edit this site

A plain HTML, CSS and JavaScript portfolio. No build tools. Double-click `index.html` to open it in your browser.

## Where things are

| I want to change… | Open this file |
|---|---|
| Home page words | `index.html` |
| The list of case studies on Home (titles, summaries, thumbnails, order) | `content/projects.js` |
| A case study's words and images | `work/case-study-1.html` (or 2, 3) |
| About or Contact words | `about.html`, `contact.html` |
| Colours, fonts, spacing for the whole site | `css/tokens.css` |
| My résumé | Replace `assets/files/resume.pdf` with your PDF, keeping the same file name |

You should rarely need the other CSS files or the `js` folder.

## Replacing placeholder text

Only change text between these two comments:

```html
<!-- EDIT BELOW -->
<p>[Problem summary: 1–2 sentences...]</p>
<!-- STOP EDITING -->
```

Replace everything from `[` to `]` with your own words. Leave the tags (`<p>`, `</p>`, `class="..."`) as they are.

To find what's left to fill in, search your files for `[` in your editor.

## Replacing a grey box with an image

1. Save the image in `assets/images/case-study-1/` (lowercase names, hyphens, no spaces).
2. Replace the whole placeholder block:

```html
<div class="placeholder" role="img" aria-label="Placeholder for ...">
  <span>Screenshot: ...</span>
</div>
```

with:

```html
<img src="../assets/images/case-study-1/home-screen.jpg" alt="Course home screen showing three module tiles">
```

- Pages in the `work` folder need `../` at the start of the path. Pages at the top level (`index.html`, `about.html`) don't.
- Always write `alt` text that says what the image shows. If an image is only decoration, use `alt=""`.
- Keep images under about 300 KB. Around 1600 pixels wide is plenty.
- For the home page thumbnails, set `image` and `imageAlt` in `content/projects.js` instead.

For video, use:

```html
<video controls src="../assets/video/walkthrough.mp4">
  <track kind="captions" src="../assets/video/walkthrough.vtt" srclang="en" label="English">
</video>
```

## Adding a case study

1. Copy `work/_template.html` and rename the copy, e.g. `safety-induction.html`.
2. Open `content/projects.js`, copy one `{ ... },` block, paste it where you want it in the order, and fill it in. Set `url` to `"work/safety-induction.html"`.

The home page row, the filter buttons and the previous/next links update on their own.

## Removing a case study

1. Delete its `{ ... },` block from `content/projects.js`.
2. Delete its HTML file from `work/`.

## Quick read and Full story

On a case study, anything inside `<div class="detail">` is hidden when a visitor picks "Quick read". The "In short" line at the top of each section always shows. Write the "In short" lines so they tell the whole story on their own.

In Quick read, each section also gets a "Read the full story" button under its "In short" line. It opens that one section, so a reader does not have to scroll back up to the switch. The button is added automatically to every section that has a `<div class="detail">`; there is nothing to add in the HTML. Its wording lives in `js/interactions.js`.

## Removing an interaction from one case study

Each interaction is one block with a comment above it starting `INTERACTION`. Delete the whole block (the "What would you do?" `<section class="checkpoint">`, or the before/after `<figure>`). Nothing else needs to change.

## The header and footer

They are repeated in every HTML file. If you add a page to the menu, update the `<nav>` in every file, including `work/_template.html`.

## Before you publish

- [ ] Search every file for `[` and replace what's left
- [ ] Put your real email and LinkedIn in `contact.html`
- [x] Replace `assets/files/resume.pdf`
- [ ] Every image has `alt` text, every video has captions
- [ ] Deidentify: no client names, logos, staff names or internal URLs in screenshots
- [ ] Fill in the "How it was tested" list in `accessibility.html` with checks you really did
- [ ] Tab through each page with the keyboard only

## Publishing on GitHub Pages

1. Create a free GitHub account and a new **public** repository.
2. Upload everything in this folder (drag and drop works on the repository page).
3. In the repository go to **Settings → Pages**, choose **Deploy from a branch**, pick `main` and `/ (root)`, and save.
4. After a minute or two your site is live at `https://your-username.github.io/repository-name/`.

`work/_template.html` is not published, because GitHub Pages skips files that start with an underscore. That's intended.

## Design versions

The site uses the "Sketchbook" style. An older style, "Jacaranda", is saved in `_versions/v1-jacaranda/` but is no longer used or kept up to date. It is not published, and the folder can be deleted at any time.

## The newer interactions

**Display settings (every page).** The button in the header is added by `js/display.js`. Visitors can choose dark mode, larger text and wider spacing, and the choice is remembered. Dark mode colours are at the bottom of `css/tokens.css`. To remove the feature, delete the `<script src="js/display.js">` line from each page's `<head>`.

**Annotated screenshot (case studies, Process section).** Numbered markers sit on an image and match the notes listed under it.
- Move a marker by changing `left` and `top` in its `style`. They are percentages across and down the image.
- Marker 1 uses `aria-describedby="note-1"` and its note has `id="note-1"`. Keep each pair matching.

**Side-by-side example (first case study, Outcome section).** Two images sit next to each other, and stack on a phone. It is a `<div class="pair">` holding two `<figure class="media">` blocks, each with an image and a caption. Copy the whole block to use it in another case study. It has no JavaScript.

**Sample connections map (second case study).** `work/samples/connections-map.html`
is a click-through copy of the tool's layout and interactions, with placeholder
text only. It is one self-contained page with its own styles, so it does not use
the site's `css/` files. To change its words, open the file and edit the block
marked EDITABLE CONTENT. The case study links to it from the "Try a sample
version" box. To remove it, delete that box from `work/case-study-2.html` and
delete the file.

**Try-it activity (case studies, Design decisions section).** Visitors put items in order with Move up and Move down buttons.
- Write the `<li>` items in a mixed-up order.
- `data-order` is each item's correct position (1 = first).
- The two hidden `<p>` lines hold the success and try-again feedback.

**My path (About page, beside My story).** A short visual summary of your story: five stops on a dashed line. It sits to the right of the text on wide screens and under it on phones.
- Each stop is one `<li>` inside `<ol class="story-path__stops">`: a handwritten label, then one short line.
- Add or remove `<li>` blocks freely. The last stop is highlighted automatically.
- Keep it matching the story text beside it.

**Step-by-step walk (third case study, Design decisions section).** Visitors click through screenshots one at a time with Previous step and Next step buttons.
- Each step is one `<li>` inside `<ol class="walk__steps">`: a heading, an image and a sentence or two.
- To add a step, copy a whole `<li>` block. To remove one, delete it. The "Step 2 of 5" count updates itself.
- Give every image an `alt` that describes what the screen shows.
- Cover names of other people in a screenshot before adding it.
- To remove the walk, delete the whole `<section class="activity walk">` block.

## Writing a case study

Tell the story of your thinking, not just the finished product. Each case study should make six things clear:

1. **The request:** what the stakeholder originally asked for.
2. **The discovery:** what your analysis found, and how the real problem differed from the request.
3. **The constraints** you worked within.
4. **The choice:** why this approach, and whether a course was the right answer at all.
5. **The evaluation:** how success was, or would be, measured.
6. **The limits of your evidence:** what you know and what you don't.

Never invent an outcome. If nothing was measured, delete the big numbers in the Outcome section and say what you set up to track. Name each case study after the problem it solved, not the deliverable.

`_content-template.docx` is a fill-in document covering all the text on the site, with a word limit for every item. Fill it in and hand it to Claude to update the pages.
