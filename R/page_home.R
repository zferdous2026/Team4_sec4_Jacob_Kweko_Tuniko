# page_home.R
# =============================================================================
# Home: the question, four key numbers, the story in chapters, and the team.
# Owner: TBD
#
# ## Your tasks
# 1. Finalise the central question wording with the team (and professor).
# 2. Check the four key numbers (`key_numbers` below) against the final
#    captions on each page; update them if a caption changes.
# 3. The chapter cards come from `chapters` in helpers.R: change a card's text
#    there (its `teaser`), not here.
# 4. Keep the page short: it should take 20 seconds to read.
# =============================================================================

# The four headline numbers (value, then a short explanation)
key_numbers <- list(
  list(value = "72%",          text = "of the differences in life expectancy between countries go with national income"),
  list(value = "5 vs 62",      text = "children per 1,000 die before age five where healthcare reaches everyone vs where it doesn't"),
  list(value = "0.60 → 0", text = "inequality and child mortality: strongly linked between countries, not over time"),
  list(value = "13×",     text = "poor countries' child mortality vs rich countries' in 2035, at current trends")
)

# Chapters shown as cards, in reading order
home_chapters <- c("wealth", "inequality", "spending", "wellbeing", "institutions",
                   "over_time", "expectations", "forecast")

homeUI <- function(id) {
  ns <- NS(id)
  
  chapter_card <- function(page) {
    ch <- chapters[[page]]
    
    actionLink(
      ns(paste0("go_", page)),
      label = tagList(
        div(class = "chapter-card-icon", shiny::icon(ch$icon)),
        div(
          span(class = "chapter-card-kicker", paste("Chapter", ch$n)),
          h5(ch$title),
          p(ch$teaser)
        )
      ),
      class = "chapter-card"
    )
  }

  div(
    class = "container-lg py-4", style = "max-width: 1100px;",

    # Hero: the question, two buttons, and the illustration
    div(class = "page-hero",
        div(class = "hero-text",
            span(class = "chapter-kicker", "Beyond Wealth"),
            h1("Beyond wealth: what is linked to better health, education and wellbeing?"),
            p(class = "hero-lead",
              "Income explains most of the differences in health, schooling and happiness ",
              "between countries. We follow 217 countries since 1960 to ask what matters ",
              "beyond it, and whether those links hold over time."),
            div(class = "hero-buttons",
                actionButton(ns("start"), tagList("Start the story ", icon("arrow-right")),
                             class = "btn-light btn-lg"),
                actionButton(ns("explore"), "Explore the data", class = "btn-outline-light btn-lg"))),
        div(class = "hero-art", tags$img(src = "img/hero.svg", alt = ""))),

    # Four key numbers
    div(class = "key-numbers",
        lapply(key_numbers, function(k)
          div(class = "key-number",
              div(class = "key-value", k$value),
              div(class = "key-text", k$text)))),

    # The story, chapter by chapter
    h3(class = "section-title", "The story in eight chapters"),
    div(class = "chapter-grid", lapply(home_chapters, chapter_card)),

    # Data at a glance
    div(class = "data-strip",
        div(tags$b(max(info$n_countries)), span("countries")),
        div(tags$b(nrow(info)), span("indicators")),
        div(tags$b(length(unique(info$source))), span("open datasets")),
        div(tags$b(paste(year_range, collapse = "–")), span("years"))),

    # Team preview, linking to About us
    div(class = "team-preview",
        div(class = "team-preview-text",
            h4("Made by Team 4"),
            p(paste0("Kweku, Tornike and Jacob, students at ", course, "."))),
        actionButton(ns("about_us"), tagList("About us ", icon("users")),
                     class = "btn-outline-primary"))
  )
}

# parent_session is the app's main session, needed to switch navbar tabs
homeServer <- function(id, parent_session) {
  moduleServer(id, function(input, output, session) {
    go <- function(page) nav_select("main_nav", page, session = parent_session)
    observeEvent(input$start, go("wealth"))
    observeEvent(input$explore, go("explorer"))
    observeEvent(input$about_us, go("about_us"))
    # One observer per chapter card
    lapply(home_chapters, function(page) {
      observeEvent(input[[paste0("go_", page)]], go(page))
    })
  })
}
