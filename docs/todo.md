# To-do list

Where the app stands and what is left, in priority order. Tick items off as you go (`- [x]`).

## Status by page

| Page | Built | Missing |
|---|---|---|
| Home | Hero, key numbers, chapter cards, team preview | Check the 4 key numbers once captions are final |
| About us | Layout, team cards | **Full names, roles, 1-2 sentence bios, photos** (see "About us" below) |
| 1. Wealth | Preston curve, animated bubbles, Lorenz curves | Page question, takeaway, final captions |
| 2. Inequality | Jacob ×2, Arthur's GDP vs Gini | Takeaway, final captions |
| 3. Public Spending | Redistribution, government spending | Page question, takeaway, captions; optional Fig 3 |
| 4. Wellbeing | Jacob's health equality vs happiness | 1-2 more figures, page question, takeaway |
| 5. Institutions | Learning, healthcare, democracy, schooling vs life expectancy | Page question, takeaway, captions |
| Over Time | Inequality change, what drove progress | Page question, takeaway, captions |
| Beating Expectations | Jacob's dumbbell, world map of scores | Fig 3 (what overperformers share), question, takeaway |
| Forecast & Models | Fan chart, model comparison, importance | Page question, takeaway; optional Neural ODE |
| Conclusion | Answer, 7 findings, summary chart, limitations, next steps | Team review of the wording |
| Explorer | Done | - |
| World Map | Map + country profile | Optional: "Change" and "Beating expectations" modes |
| Data & Methods | Done: sources, pipeline diagram, how to read our numbers, coverage chart, indicator table, limits, reading, downloads | Check the background reading references |

Unfinished figures, "TODO" page questions and takeaways are **hidden from visitors** automatically. To see them while working, set `show_drafts <- TRUE` in `R/helpers.R`.

## 1. Now (housekeeping)
- [ ] Commit and push everything (charts, fixes, new data script, design).
- [x] Remove Foreign Money (page, notebook, numbering, docs, report outline).
- [ ] Delete repo clutter: `GiniMAP.Rmd` (duplicate), the 44 MB OECD CSV, `gini_world_data.csv`; retire the old `FINAL...` notebooks once their authors agree.
- [ ] Remove `install.packages()` lines from `graphs.Rmd`.

## 2. About us (needs the team)
- [ ] Full name, role and a 1-2 sentence bio for each person in `R/page_about_us.R`.
- [ ] Optional photos: put square images in `www/team/` (e.g. `www/team/jacob.jpg`) and set `photo = "team/jacob.jpg"`. Without a photo the card shows initials.
- [ ] Confirm the course name and add the professor in "Acknowledgements".

## 3. Content gaps
- [x] Beating Expectations Fig 2: world map of scores.
- [ ] Beating Expectations Fig 3: what overperformers have in common.
- [ ] Wellbeing: a second figure (e.g. "once income is counted, almost nothing else predicts happiness").
- [x] Conclusion page: answer, findings, summary chart, limitations, next steps.
- [ ] Team review of the Conclusion wording (`R/page_conclusion.R`).
- [x] Data & Methods page: coverage chart, indicator table, CSV downloads, pipeline diagram, limits.
- [ ] Check the three background reading references on Data & Methods against the originals.

## 4. Words (every page)
- [ ] Page question and takeaway (currently hidden because they say TODO).
- [ ] Final captions: replace "Preliminary ... TODO" with 2-3 plain sentences; check every number in the notebooks.
- [ ] Association language throughout ("is linked to", never "causes").

## 5. Finish
- [ ] Report (`report/report.Rmd`): one section per page; check every citation.
- [ ] Deploy (e.g. shinyapps.io) and click through the whole story on a laptop and a phone.
- [ ] Check SWIID's licence allows including its data file.
- [ ] Optional: Neural ODE on the Forecast page; map modes; dark mode switch.
