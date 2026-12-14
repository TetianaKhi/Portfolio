# Builds _content-template.docx, the fill-in document for all site text.
# Run from the project folder:  ruby -E UTF-8:UTF-8 _tools/build-content-template.rb [output.docx]
# Needs only Ruby and the "zip" command, both built into macOS.
require "fileutils"
require "tmpdir"
OUT = File.expand_path(ARGV[0] || "_content-template.docx")

body = []
def x(s); s.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;"); end
# Turn text containing <b>..</b> into Word runs.
def runs(t, size = nil)
  sz = size ? "<w:sz w:val=\"#{size}\"/><w:szCs w:val=\"#{size}\"/>" : ""
  t.split(/(<b>.*?<\/b>)/).reject(&:empty?).map { |part|
    bold = part =~ /\A<b>(.*)<\/b>\z/m
    "<w:r><w:rPr>#{bold ? '<w:b/>' : ''}#{sz}</w:rPr><w:t xml:space=\"preserve\">#{x(bold ? $1 : part)}</w:t></w:r>"
  }.join
end
W = [1100, 5000, 2700, 6038]   # column widths
cell = ->(i, inner, shade = false) {
  "<w:tc><w:tcPr><w:tcW w:w=\"#{W[i]}\" w:type=\"dxa\"/>#{shade ? '<w:shd w:val="clear" w:color="auto" w:fill="E6E6E6"/>' : ''}</w:tcPr>#{inner}</w:tc>"
}
cp = ->(t) { "<w:p><w:pPr><w:spacing w:before=\"40\" w:after=\"40\"/></w:pPr>#{runs(t, 20)}</w:p>" }
h = ->(lvl, t) { style = lvl == 1 ? "Title" : "Heading#{lvl - 1}"; body << "<w:p><w:pPr><w:pStyle w:val=\"#{style}\"/></w:pPr>#{runs(t)}</w:p>" }
para = ->(t) { body << "<w:p>#{runs(t)}</w:p>" }
list = ->(items) { items.each { |li| body << "<w:p><w:pPr><w:pStyle w:val=\"ListBullet\"/><w:numPr><w:ilvl w:val=\"0\"/><w:numId w:val=\"1\"/></w:numPr></w:pPr>#{runs(li)}</w:p>" } }
table = ->(rows) {
  t = "<w:tbl><w:tblPr><w:tblW w:w=\"#{W.sum}\" w:type=\"dxa\"/><w:tblBorders>" +
      %w[top left bottom right insideH insideV].map { |b| "<w:#{b} w:val=\"single\" w:sz=\"6\" w:space=\"0\" w:color=\"808080\"/>" }.join +
      "</w:tblBorders><w:tblLayout w:type=\"fixed\"/><w:tblCellMar><w:top w:w=\"60\" w:type=\"dxa\"/><w:left w:w=\"110\" w:type=\"dxa\"/><w:bottom w:w=\"60\" w:type=\"dxa\"/><w:right w:w=\"110\" w:type=\"dxa\"/></w:tblCellMar></w:tblPr><w:tblGrid>" +
      W.map { |w| "<w:gridCol w:w=\"#{w}\"/>" }.join + "</w:tblGrid>"
  t << "<w:tr><w:trPr><w:cantSplit/><w:tblHeader/></w:trPr>" + ["ID", "What to write", "Limit", "Your content"].each_with_index.map { |c, i| cell.(i, cp.("<b>#{c}</b>"), true) }.join + "</w:tr>"
  rows.each { |id, what, limit|
    what = what.sub(/\AQUICK\./, "<b>QUICK.</b>")
    t << "<w:tr><w:trPr><w:cantSplit/><w:trHeight w:val=\"760\" w:hRule=\"atLeast\"/></w:trPr>" +
         cell.(0, cp.("<b>#{id}</b>")) + cell.(1, cp.(what)) + cell.(2, cp.(limit)) + cell.(3, cp.("")) + "</w:tr>"
  }
  body << t + "</w:tbl>" << "<w:p/>"
}

# ------------------------------------------------------------------ content
h.(1, "Portfolio content template")
para.("<b>Tetiana Khinevych, Learning Experience Designer</b>")
para.("Fill in the right-hand column of each table, then send this file back. Every row has an ID (for example B2 or CS1-17) that matches one place on the website, so the text can be put in exactly the right spot.")

h.(2, "How to fill this in")
list.([
 "<b>Type only in the \"Your content\" column.</b> Leave the other columns as they are.",
 "<b>Stay within the limit.</b> Limits are in words unless they say characters. Characters include spaces. A little under is fine; over the limit may break the layout.",
 "<b>Not ready yet?</b> Leave the cell empty and the placeholder stays on the site.",
 "<b>Don't need a row?</b> Type REMOVE and that item is taken off the page.",
 "<b>Images and video:</b> type the file name (for example home-screen.jpg) and send the files alongside this document. Use lowercase names with hyphens and no spaces. JPG or PNG, about 1600 pixels wide, under 300 KB each.",
 "<b>Alt text</b> is one sentence that describes what an image shows, for people who cannot see it.",
 "<b>Deidentify:</b> no client names, logos, staff names or internal web addresses in text or screenshots. Describe the organisation instead, for example \"a Queensland health service\".",
 "<b>Write in plain language.</b> Short sentences, no jargon.",
])

h.(2, "How to tell each case study")
para.("The finished course proves that something was built. It does not prove that the right thing was built. Each case study should make your reasoning visible, so a hiring manager can judge your analysis and judgement. Make these six things clear:")
list.([
 "<b>The request.</b> What the stakeholder originally asked for.",
 "<b>The discovery.</b> What your analysis found, especially where the real performance problem differed from the request, or where people knew the rule but struggled to apply it.",
 "<b>The constraints.</b> Time, budget, technology, access to learners, policy.",
 "<b>The choice.</b> Why you chose this approach over the alternatives, including whether a course was the right answer at all.",
 "<b>The evaluation.</b> How success was, or would be, measured.",
 "<b>The limits of your evidence.</b> What you know, what you would have measured, and what was not available.",
])
para.("<b>Never invent an outcome.</b> If something was not measured, say so and describe what you would track. \"Post-launch data was not yet available\" is a strong, honest sentence. Name each project after the problem it solved, not the deliverable: \"Reducing expense report errors\", not \"Expense reporting refresher\".")

h.(2, "How much writing is involved")
list.([
 "Part A, site-wide details: about 60 words",
 "Part B, Home page: about 270 words",
 "Part C, About page: about 500 words",
 "Part D, Contact page: about 35 words",
 "Part E, Accessibility page: about 85 words",
 "Parts F, G and H, one case study each: up to about 2,400 words each, or about 800 words if you only fill in the rows marked QUICK",
])
para.("Rows marked <b>QUICK</b> in a case study are the ones shown in Quick read mode. If you are short of time, fill those in first: together they tell the whole story.")

h.(2, "Part A. Site-wide details")
table.([
 ["A1", "Site description for Google results. Who you are, what you design and for which sectors.", "Max 155 characters"],
 ["A2", "Email address to show on the site", "1 address"],
 ["A3", "LinkedIn profile web address", "1 link"],
 ["A4", "Résumé PDF: file name of the PDF you are sending", "File name"],
 ["A5", "One sentence about the résumé, e.g. two pages, updated November 2026", "Max 20 words"],
 ["A6", "Professional photo: file name. Portrait orientation, at least 800 pixels wide.", "File name"],
 ["A7", "Alt text for the photo", "Max 15 words"],
])

h.(2, "Part B. Home page")
table.([
 ["B1", "Headline. What you do and who it helps.", "Max 12 words"],
 ["B2", "Value statement. The kinds of organisations you work with and the difference your learning design makes.", "1–2 sentences, max 40 words"],
 ["B3", "How I work, step 1 Discover. How you find the real performance problem behind a training request.", "1–2 sentences, max 30 words"],
 ["B4", "How I work, step 2 Define. How you set outcomes and success measures with stakeholders.", "1–2 sentences, max 30 words"],
 ["B5", "How I work, step 3 Design. How you storyboard and prototype, and who you test with.", "1–2 sentences, max 30 words"],
 ["B6", "How I work, step 4 Develop. How you build, check accessibility and review with experts.", "1–2 sentences, max 30 words"],
 ["B7", "How I work, step 5 Evaluate. How you measure impact after launch and improve.", "1–2 sentences, max 30 words"],
 ["B8", "Short bio. Your background, the sectors you know and what you care about as a designer.", "2–3 sentences, max 60 words"],
])

h.(2, "Part C. About page")
rows = [
 ["C1", "Page description for Google results. Your experience and approach.", "Max 155 characters"],
 ["C2", "Opening. Who you are and the kind of learning problems you like solving.", "1–2 sentences, max 35 words"],
 ["C3", "My story, paragraph 1. How you came to learning design and what you bring from earlier roles.", "3–4 sentences, 60–80 words"],
 ["C4", "My story, paragraph 2. The sectors you have worked in, the scale of the projects and what you are known for.", "3–4 sentences, 60–80 words"],
 ["C5", "My story, paragraph 3. What you are looking for next and why Brisbane.", "2–3 sentences, 40–60 words"],
]
(1..4).each { |n|
  rows << ["C#{4 + 2 * n}", "Principle #{n}: title, e.g. Start with the job, not the content", "3–6 words"]
  rows << ["C#{5 + 2 * n}", "Principle #{n}: explanation, with a short real example if you can", "1–2 sentences, max 35 words"]
}
rows += [
 ["C14", "Tools. The site currently lists: Articulate Storyline, Articulate Rise, H5P, Figma, Canva, Adobe Premiere Pro, Camtasia, Synthesia, Canvas, Moodle, iLearn, SharePoint, PowerPoint, Word, Microsoft Forms, Accessible PDF, Claude Code, HTML and CSS. Write any to add or remove.", "List"],
 ["C15", "Qualification 1: name, institution, year", "Max 15 words"],
 ["C16", "Qualification 2: name, institution, year", "Max 15 words"],
 ["C17", "Certification or membership, e.g. accessibility training, professional association", "Max 15 words"],
 ["C18", "Testimonial from a manager, client or colleague. Real quotes only.", "1–2 sentences, max 40 words"],
 ["C19", "Testimonial: their role and organisation type (no names needed)", "Max 10 words"],
]
table.(rows)

h.(2, "Part D. Contact page")
table.([["D1", "Availability. The kinds of roles you are open to, where you are based and when you can start.", "1–2 sentences, max 35 words"]])

h.(2, "Part E. Accessibility page")
para.("Only list checks you have really done. These can wait until the site is finished.")
table.([
 ["E1", "Check 1, e.g. Keyboard-only walkthrough of every page, month and year", "Max 15 words"],
 ["E2", "Check 2, e.g. VoiceOver on Safari, month and year", "Max 15 words"],
 ["E3", "Check 3, e.g. WAVE and axe automated checks, month and year", "Max 15 words"],
 ["E4", "Known limits. Anything not yet fully accessible and what you are doing about it. Type NONE if there are none.", "1–2 sentences, max 40 words"],
])

%w[F G H].each_with_index do |part, i|
  n = i + 1; k = 0
  id = -> { k += 1; "CS#{n}-#{k.to_s.rjust(2, '0')}" }
  h.(2, "Part #{part}. Case study #{n}")
  para.("Tell the story of your thinking, from the request to what you know about the result. Rows marked QUICK appear in Quick read mode.")

  h.(3, "Listing on the Home page")
  table.([
   [id.(), "QUICK. Project title. Name the problem you solved, not the deliverable, e.g. Reducing expense report errors", "4–8 words"],
   [id.(), "Short name for the web address, e.g. expense-report-errors", "2–3 words, lowercase with hyphens"],
   [id.(), "Sector or sectors: Government, Health, Education or Infrastructure", "1–2 sectors"],
   [id.(), "Home page summary. The problem and what you did about it.", "1 sentence, max 25 words"],
   [id.(), "Headline result. One measured number, e.g. completion up from 54% to 91%. If nothing was measured, the measure you set up to track, e.g. Tracking first-pass approval rate", "Max 12 words"],
   [id.(), "Tool tags, e.g. Articulate Storyline, Figma, Canvas", "Up to 4 tools"],
   [id.(), "Thumbnail image: file name", "File name"],
   [id.(), "Thumbnail image: alt text", "Max 15 words"],
   [id.(), "Page description for Google results. The problem, what you did and what you know about the result.", "Max 155 characters"],
  ])

  h.(3, "Title area and snapshot")
  table.([
   [id.(), "QUICK. One-line summary. The problem, what you did about it and what you know about the result.", "Max 25 words"],
   [id.(), "QUICK. Snapshot: Sector, e.g. State government", "Max 4 words"],
   [id.(), "QUICK. Snapshot: Audience, e.g. 1,200 frontline staff", "Max 5 words"],
   [id.(), "QUICK. Snapshot: My role, e.g. Lead learning designer", "Max 5 words"],
   [id.(), "QUICK. Snapshot: Timeline, e.g. 12 weeks, 2025", "Max 5 words"],
   [id.(), "QUICK. Snapshot: Tools, e.g. Storyline, Figma, Canvas", "Max 6 words"],
   [id.(), "QUICK. Hero image, the finished product at its best: file name", "File name"],
   [id.(), "Hero image: alt text", "Max 15 words"],
   [id.(), "Hero image: caption saying what the image shows", "1 sentence, max 20 words"],
  ])

  h.(3, "1. Problem: the request and what you found")
  table.([
   [id.(), "QUICK. In short. What wasn't working, for whom, and what it was costing the organisation.", "1–2 sentences, max 40 words"],
   [id.(), "Context. The organisation (deidentified), what triggered the project and what had been tried before.", "2–3 sentences, max 60 words"],
   [id.(), "The request. What the stakeholder originally asked for, e.g. a refresher course on the policy.", "1–2 sentences, max 30 words"],
   [id.(), "The discovery. What your analysis showed the real performance problem was, and how it differed from the request, e.g. people knew the policy but struggled to apply it to unusual cases.", "2–3 sentences, max 60 words"],
   [id.(), "How you know. Your evidence, e.g. error data, interviews, observation. Include a number if you have one.", "1–2 sentences, max 40 words"],
   [id.(), "Image of the original training, or a chart showing the problem: file name", "File name"],
   [id.(), "Image: alt text", "Max 15 words"],
   [id.(), "Image: caption. What it shows and why it mattered.", "1 sentence, max 20 words"],
  ])

  h.(3, "2. Audience")
  table.([
   [id.(), "QUICK. In short. Who the learners are, how many, and the one thing about them that shaped the design most.", "1–2 sentences, max 40 words"],
   [id.(), "Research. How you learned about the learners, e.g. interviews, surveys, shadowing, LMS data.", "2–3 sentences, max 60 words"],
   [id.(), "Learner profile 1: name and job, e.g. Sam, new field officer", "Max 8 words"],
   [id.(), "Learner profile 1: needs", "1 sentence, max 20 words"],
   [id.(), "Learner profile 1: barriers, e.g. no desk, shared devices, 10-minute windows", "1 sentence, max 20 words"],
   [id.(), "Learner profile 2: name and job", "Max 8 words"],
   [id.(), "Learner profile 2: needs", "1 sentence, max 20 words"],
   [id.(), "Learner profile 2: barriers", "1 sentence, max 20 words"],
   [id.(), "Accessibility and inclusion. Needs you designed for, e.g. screen reader users, low literacy, English as an additional language.", "1–2 sentences, max 40 words"],
  ])

  h.(3, "3. My role")
  table.([
   [id.(), "QUICK. In short. Your title on the project and what you were personally responsible for.", "1–2 sentences, max 40 words"],
   [id.(), "Team. Who else was involved and how you worked together.", "1–2 sentences, max 40 words"],
   [id.(), "Responsibility 1. Start with a verb, e.g. Led discovery interviews with 14 staff", "Max 12 words"],
   [id.(), "Responsibility 2", "Max 12 words"],
   [id.(), "Responsibility 3", "Max 12 words"],
   [id.(), "Responsibility 4", "Max 12 words"],
  ])

  h.(3, "4. Process: constraints, then idea to final deliverable")
  para.("The four stage names can be changed. Write a new name at the start of the text if you want a different one.")
  rows = [
   [id.(), "QUICK. In short. The path from first idea to final deliverable, and the model you followed if any, e.g. ADDIE, SAM, action mapping.", "1–2 sentences, max 40 words"],
   [id.(), "Constraint 1, e.g. Six weeks from brief to launch", "Max 15 words"],
   [id.(), "Constraint 2, e.g. Learners share devices and have 10-minute windows", "Max 15 words"],
   [id.(), "Constraint 3, e.g. No budget for video or voiceover", "Max 15 words"],
  ]
  [["Idea", "The first concept and where it came from.", "Photo of an early sketch, sticky notes or whiteboard"],
   ["Storyboard", "How you structured the content and what stakeholders changed.", "Storyboard page or content outline"],
   ["Prototype and test", "What you built to test, who tested it and what you learned.", "Wireframe or first prototype screenshot"],
   ["Final deliverable", "What was launched, where it lives and how it was rolled out.", "Video walkthrough of about 60 seconds (needs captions and a transcript), or a final screenshot"]].each { |name, what, img|
    rows << [id.(), "Stage: #{name}. #{what}", "2–3 sentences, max 50 words"]
    rows << [id.(), "Stage: #{name}. #{img}: file name and alt text", "File name, plus alt text max 15 words"]
    rows << [id.(), "Stage: #{name}. Caption", "1 sentence, max 20 words"]
  }
  table.(rows)

  h.(3, "4a. Interaction: annotated screenshot")
  para.("One key screen from the final product with three numbered markers. Each marker points at a part of the screen and has a note explaining why it is there. Use the notes to show reasoning: what learner need or test finding led to that element.")
  rows = [
   [id.(), "Screenshot of one key screen: file name", "File name"],
   [id.(), "Screenshot: alt text", "Max 15 words"],
   [id.(), "Caption saying which screen this is", "1 sentence, max 20 words"],
  ]
  (1..3).each { |m|
    rows << [id.(), "Marker #{m}: name of the element, e.g. Progress bar", "Max 4 words"]
    rows << [id.(), "Marker #{m}: why it is there, e.g. testers felt lost without it", "1 sentence, max 20 words"]
    rows << [id.(), "Marker #{m}: where it sits on the screenshot, e.g. top left, on the progress bar", "Max 10 words"]
  }
  table.(rows)

  h.(3, "4b. Interaction: What would you do?")
  para.("A real dilemma from the project. The visitor picks an option, then sees feedback and what you did. Shown in Quick read mode too.")
  rows = [
   [id.(), "QUICK. Dilemma. A real tension you faced, e.g. the experts wanted 40 slides of policy but learners only had 15 minutes.", "2–3 sentences, max 50 words"],
   [id.(), "QUICK. Question, e.g. How would you handle it?", "1 sentence, max 15 words"],
  ]
  %w[A B C].each { |o| rows << [id.(), "QUICK. Option #{o}: a believable choice", "Max 20 words"] }
  %w[A B C].each { |o| rows << [id.(), "QUICK. Feedback for option #{o}: what this choice would have led to", "1–2 sentences, max 30 words"] }
  rows << [id.(), "QUICK. What I did. What you chose, why, and what happened as a result.", "2–3 sentences, max 50 words"]
  table.(rows)

  h.(3, "5. Design decisions: why this approach")
  rows = [
   [id.(), "QUICK. In short. The two or three choices that made the biggest difference.", "1–2 sentences, max 40 words"],
   [id.(), "QUICK. Before and after slider: BEFORE image file name and alt text. Both images must be the same size.", "File name, plus alt text max 15 words"],
   [id.(), "QUICK. Before and after slider: AFTER image file name and alt text", "File name, plus alt text max 15 words"],
   [id.(), "QUICK. Before and after slider: caption. The biggest change and why you made it.", "1 sentence, max 20 words"],
   [id.(), "Was a course the right solution? What you considered instead of, or alongside, training, e.g. a job aid, a checklist, a process fix, and why you landed where you did.", "2–3 sentences, max 50 words"],
  ]
  (1..2).each { |d|
    rows << [id.(), "Decision #{d}: name, e.g. Scenarios instead of slides", "3–6 words"]
    rows << [id.(), "Decision #{d}: options I considered", "1–2 sentences, max 35 words"]
    rows << [id.(), "Decision #{d}: why I chose this. Link it to a learning principle or a learner need.", "1–2 sentences, max 35 words"]
    rows << [id.(), "Decision #{d}: evidence. Test result, feedback or research that backed it.", "1 sentence, max 20 words"]
  }
  table.(rows)

  h.(3, "5a. Interaction: try-it activity")
  para.("A small sample from the real course. The visitor puts four items in the right order. Write the items in the CORRECT order here; the website will shuffle them. Choose a task that mirrors a decision learners really make at work. Shown in Quick read mode too.")
  rows = [[id.(), "QUICK. Set-up. Say this is a sample from the real course and what to do, e.g. Put the steps for reporting a hazard in the right order.", "1–2 sentences, max 35 words"]]
  %w[first second third fourth].each { |o| rows << [id.(), "QUICK. Item that belongs #{o}", "Max 12 words"] }
  rows += [
   [id.(), "QUICK. Success feedback. Confirm it is right and say why the order matters.", "1–2 sentences, max 35 words"],
   [id.(), "QUICK. Try-again hint that nudges without giving the answer", "1 sentence, max 20 words"],
   [id.(), "QUICK. Why I designed it this way. Link the activity to the performance problem or a learning principle.", "1–2 sentences, max 35 words"],
  ]
  table.(rows)

  h.(3, "6. Outcome: what you know and what you don't")
  para.("Use numbers only if they were measured. If they were not, type REMOVE in the three result rows and use the evaluation and limits rows instead.")
  rows = [[id.(), "QUICK. In short. What you know happened, with numbers only if they were measured. If results are not available yet, say so and name what you set up to track.", "1–2 sentences, max 40 words"]]
  (1..3).each { |s|
    rows << [id.(), "QUICK. Measured result #{s}: the number, e.g. 91%. Type REMOVE if not measured.", "1 number"]
    rows << [id.(), "QUICK. Measured result #{s}: what the number measures", "Max 8 words"]
  }
  rows += [
   [id.(), "How I evaluated it. What you measured, or proposed to measure, and when, e.g. first-pass approval rates, recurring error types, learner feedback.", "2–3 sentences, max 60 words"],
   [id.(), "What I know and what I don't. What data you had, what you could not access, and what you would measure with more time.", "1–3 sentences, max 60 words"],
   [id.(), "Testimonial from a stakeholder or learner. Real quotes only; type REMOVE if you have none.", "1–2 sentences, max 40 words"],
   [id.(), "Testimonial: role and organisation type, e.g. Program Manager, state government agency", "Max 10 words"],
   [id.(), "What I'd do next. What you learned and what you would change or add with more time.", "2–3 sentences, max 50 words"],
  ]
  table.(rows)
end

h.(2, "Before you send this back")
list.([
 "Every image and video named in this document is attached or in the project's assets folder.",
 "Screenshots are deidentified: no client names, logos, staff names or internal web addresses.",
 "Videos have captions, or you have noted that captions are still needed.",
 "Every number and quote is real, and one you are allowed to share.",
 "Each case study says what you were asked for, what you found, and why you chose your approach.",
 "Your résumé PDF and professional photo are attached.",
])

# ------------------------------------------------------------------ packaging
NS = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"'
XML = %(<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n)
doc = %(#{XML}<w:document #{NS}><w:body>#{body.join}<w:sectPr><w:pgSz w:w="16838" w:h="11906" w:orient="landscape"/><w:pgMar w:top="1000" w:right="1000" w:bottom="1000" w:left="1000" w:header="500" w:footer="500" w:gutter="0"/></w:sectPr></w:body></w:document>)
hd = ->(sid, name, size, before, after, lvl) { %(<w:style w:type="paragraph" w:styleId="#{sid}"><w:name w:val="#{name}"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:spacing w:before="#{before}" w:after="#{after}"/>#{lvl ? "<w:outlineLvl w:val=\"#{lvl}\"/>" : ""}</w:pPr><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:sz w:val="#{size}"/><w:szCs w:val="#{size}"/></w:rPr></w:style>) }
styles = %(#{XML}<w:styles #{NS}><w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial" w:eastAsia="Arial"/><w:sz w:val="22"/><w:szCs w:val="22"/><w:lang w:val="en-AU"/></w:rPr></w:rPrDefault><w:pPrDefault><w:pPr><w:spacing w:after="120" w:line="264" w:lineRule="auto"/></w:pPr></w:pPrDefault></w:docDefaults><w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/></w:rPr></w:style>#{hd.("Title", "Title", 48, 0, 160, nil)}#{hd.("Heading1", "heading 1", 34, 420, 140, 0)}#{hd.("Heading2", "heading 2", 26, 280, 100, 1)}<w:style w:type="paragraph" w:styleId="ListBullet"><w:name w:val="List Bullet"/><w:basedOn w:val="Normal"/><w:qFormat/><w:pPr><w:spacing w:after="80"/></w:pPr></w:style></w:styles>)
numbering = %(#{XML}<w:numbering #{NS}><w:abstractNum w:abstractNumId="0"><w:multiLevelType w:val="hybridMultilevel"/><w:lvl w:ilvl="0"><w:start w:val="1"/><w:numFmt w:val="bullet"/><w:lvlText w:val="&#8226;"/><w:lvlJc w:val="left"/><w:pPr><w:ind w:left="500" w:hanging="300"/></w:pPr></w:lvl></w:abstractNum><w:num w:numId="1"><w:abstractNumId w:val="0"/></w:num></w:numbering>)
types = %(#{XML}<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/><Override PartName="/word/numbering.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.numbering+xml"/></Types>)
rels = %(#{XML}<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>)
drels = %(#{XML}<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/numbering" Target="numbering.xml"/></Relationships>)

Dir.mktmpdir do |dir|
  FileUtils.mkdir_p(["#{dir}/_rels", "#{dir}/word/_rels"])
  File.write("#{dir}/[Content_Types].xml", types); File.write("#{dir}/_rels/.rels", rels)
  File.write("#{dir}/word/document.xml", doc); File.write("#{dir}/word/styles.xml", styles)
  File.write("#{dir}/word/numbering.xml", numbering); File.write("#{dir}/word/_rels/document.xml.rels", drels)
  FileUtils.rm_f(OUT)
  Dir.chdir(dir) { system("zip", "-X", "-q", OUT, "[Content_Types].xml") && system("zip", "-X", "-q", "-r", "-D", OUT, "_rels", "word") } or abort "zip failed"
end
puts "Wrote #{OUT} (#{body.count { |b| b.start_with?('<w:tbl>') }} tables)"
