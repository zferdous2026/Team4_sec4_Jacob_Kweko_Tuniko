# page_about_us.R
# =============================================================================
# About us: who we are, what the project is, how we built it.
# Owner: everyone (each person edits their own entry in `team` below)
#
# ## Your tasks
# 1. Fill in your full name and a short bio in `team`.
#    Entries that still say "TODO" are hidden from visitors.
# 2. Optional photo: put a square image in www/team/ (e.g. www/team/jacob.jpg)
#    and set photo = "team/jacob.jpg". Without a photo, your initials are shown.
# 3. `acknowledgements` (below) says how Claude was
#    used; add a thank-you to the professor there if you like.
# =============================================================================

team <- list(
  list(name = "Kweku Arthur-Mensah", initials = "KA", photo = "team/kweku.jpg",
       bio  = paste("My name is Kweku Arthur-Mensah, and I am a sophomore at Washington and Lee",
                    "University majoring in neuroscience on the pre-med track. I have wrestled for",
                    "over seven years and now compete as a Division III wrestler. Outside of",
                    "athletics and academics, I enjoy spending time with friends, training at the",
                    "gym, and trying new food.")),
  list(name = "Tornike Khabeishvili", initials = "TK", photo = "team/tornike.jpg",
       bio  = paste("My name is Tornike Khabeishvili, and I am a first-year at Washington and Lee University",
                    "from Batumi, Georgia. I plan to double major in economics and politics with a",
                    "minor in data science, with the goal of a career in economic consulting.",
                    "Before college, I managed wine service for a Georgian wine business and spent",
                    "a high school exchange year in Missouri. Outside the classroom, I enjoy",
                    "lifting, running, hiking, and reading about history and geopolitics.")),
  list(name = "Jacob De Fonseka", initials = "JD", photo = "team/jacob.jpg",
       bio  = paste("My name is Jacob De Fonseka, and I am a sophomore at Washington and Lee",
                    "University studying neuroscience on the pre-med track. I am from Ocean",
                    "Township, New Jersey, and my parents emigrated from Sri Lanka. I hope to become",
                    "a physician and am considering dermatology, anesthesiology, and cardiology.",
                    "After years in track and field, I now serve as an assistant coach for the",
                    "Washington and Lee track team. I also work as an EMT, volunteer with Remote",
                    "Area Medical, and serve as Treasurer of Students Providing Aid (SPAid). In my",
                    "free time, I enjoy the gym, surfing, good food, and time with friends and family."))
)

course <- "Washington and Lee University"
# Shown under "Acknowledgements" on About us. Add a line thanking the
# professor here if you like.
acknowledgements <- paste(
  "We used Claude, an AI assistant made by Anthropic, to help build this project:",
  "writing and debugging the R code for the data pipeline, charts and website,",
  "designing the site, and drafting some of its text. We chose the questions and",
  "data, reviewed its work, and are responsible for the final result.")

# A round photo, or a coloured circle with the person's initials (drawn as SVG)
avatar <- function(person, colour) {
  if (!is.null(person$photo) && file.exists(file.path("www", person$photo))) {
    return(tags$img(src = person$photo, class = "avatar", alt = person$name))
  }
  HTML(sprintf(
    '<svg class="avatar" viewBox="0 0 100 100" role="img" aria-label="%s">
       <circle cx="50" cy="50" r="50" fill="%s"/>
       <text x="50" y="50" text-anchor="middle" dominant-baseline="central"
             font-family="Fraunces, Georgia, serif" font-size="38" fill="#ffffff">%s</text>
     </svg>', person$name, colour, person$initials))
}

avatar_colours <- c("#1c5cab", "#3987e5", "#0d366b")

team_card <- function(person, colour) {
  div(class = "team-card",
      avatar(person, colour),
      h4(person$name),
      if (!is_draft(person$role)) p(class = "team-role", person$role),
      if (!is_draft(person$bio) || show_drafts) p(class = "team-bio", person$bio))
}

aboutUsUI <- function(id) {
  ns <- NS(id)

  div(
    class = "container-lg py-4", style = "max-width: 1000px;",

    # Header band with the team illustration
    div(class = "page-hero page-hero-small",
        div(class = "hero-text",
            span(class = "chapter-kicker", "About us"),
            h1("Team 4"),
            p(class = "hero-lead",
              "Three students asking one question with open data: beyond how rich a ",
              "country is, what makes its people healthier, better educated and happier?"),
            p(class = "hero-course", course)),
        div(class = "hero-art", tags$img(src = "img/team.svg", alt = ""))),

    h3(class = "section-title", "Who we are"),
    div(class = "team-grid",
        lapply(seq_along(team), function(i) team_card(team[[i]], avatar_colours[i]))),

    h3(class = "section-title", "What this project is"),
    layout_columns(
      col_widths = c(4, 4, 4),
      div(class = "feature",
          div(class = "feature-icon", icon("magnifying-glass-chart")),
          h5("A question, not a dashboard"),
          p("Each chapter answers one part of the question with a few charts, ",
            "in the order you would read an article.")),
      div(class = "feature",
          div(class = "feature-icon", icon("database")),
          h5("Four open datasets"),
          p("World Bank indicators, SWIID inequality estimates, the World Happiness ",
            "Report and V-Dem institutions data, for 217 countries since 1960.")),
      div(class = "feature",
          div(class = "feature-icon", icon("chart-line")),
          h5("Honest numbers"),
          p("We report links between countries, check whether they hold over time, ",
            "and test our forecasts on years the models never saw."))
    ),

    h3(class = "section-title", "How we built it"),
    p("The site is written in R with Shiny, bslib and plotly. The data is cleaned by ",
      "scripts in the project's data-raw folder, every chart is worked out first in a ",
      "notebook, and the forecasting models are trained once and saved, so the site only ",
      "reads their results. The code is on ",
      # HTML() keeps the link and the full stop together (no space between)
      HTML('<a href="https://github.com/zferdous2026/Team4_sec4_Jacob_Kweko_Tuniko" target="_blank">GitHub</a>.')),

    if (!is_draft(acknowledgements) || show_drafts) tagList(
      h3(class = "section-title", "Acknowledgements"),
      p(acknowledgements)
    )
  )
}

aboutUsServer <- function(id) {
  moduleServer(id, function(input, output, session) {})
}
