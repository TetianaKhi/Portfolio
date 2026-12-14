/* =========================================================
   YOUR LIST OF CASE STUDIES
   ---------------------------------------------------------
   The home page rows and the "previous / next" links on each
   case study are built from this list, in this order.

   TO ADD A CASE STUDY
     1. Copy work/_template.html and rename the copy
        (lowercase, hyphens, no spaces: e.g. safety-induction.html).
     2. Copy one { ... } block below, paste it where you want it
        to appear, and fill it in.

   TO REMOVE ONE
     Delete its { ... } block here, then delete its HTML file.

   RULES THAT KEEP IT WORKING
     - Keep the quote marks "like this" around every piece of text.
     - Every line inside a block ends with a comma.
     - Every block ends with },
   ========================================================= */

const PROJECTS = [
  {
    title: "Fixing inaccessible resources at the source",
    url: "work/case-study-1.html",
    sectors: ["Education"],           // used by the filter buttons. Can be more than one: ["Health", "Education"]
    summary: "While remediating about 2,000 staff-made resources, I saw the problem would return, so I proposed and built a course that teaches staff accessible design.",
    result: "52 learners by the end of the first term, and part of onboarding in several business areas",
    tags: ["Scenario-based learning", "WCAG 2.1 AA", "iLearn"],
    image: "assets/images/case-study-1/hero.png",   // leave "" to show a grey box
    imageLabel: "Thumbnail: course home screen",   // text shown in the grey box
    imageAlt: "Banner for the Accessibility Essentials course, with a laptop showing the course home screen.",
  },
  {
    title: "Connecting three complex frameworks in one tool",
    url: "work/case-study-2.html",
    sectors: ["Education"],
    summary: "Teachers work with three complex frameworks: twelve High-impact Practices, the Model of Pedagogy and the science of learning. I designed and built an interactive tool that shows how all three connect, with no hierarchy.",
    result: "Tested with teachers, advisers and office staff, then approved and published as version 1",
    tags: ["HTML and CSS", "Claude Code", "Illustrator", "SharePoint"],
    image: "assets/images/case-study-2/hero.png",
    imageLabel: "Thumbnail: the interactive tool",
    imageAlt: "Interactive diagram with twelve practice icons in a circle around a central wheel, inside an orange ring.",
  },
  {
    title: "Getting 878 team members involved in innovation",
    url: "work/case-study-3.html",
    sectors: ["Infrastructure"],
    summary: "Research showed many employees did not know about Unitywater's Innovation Challenge or found its platform confusing, so I redesigned the challenge pages and the challenge experience to increase participation.",
    result: "In the 2024 challenge, 35 people submitted 47 ideas and 125 people cast 750 votes",
    tags: ["Journey mapping", "UX testing", "Brightidea"],
    image: "assets/images/case-study-3/challenge-home-2024.png",
    imageLabel: "Thumbnail: challenge home page",
    imageAlt: "Challenge home page with the title Inspiring communities to value every drop over an aerial photo of a lake.",
  },
];
