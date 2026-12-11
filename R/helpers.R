# helpers.R
# =============================================================================
# Shared pieces used by every page: indicator lists, placeholders, shared
# controls and the "Next ->" navigation.
#
# Shiny automatically runs every file in the R/ folder (in alphabetical order)
# before app.R, so everything defined here is available to all pages.
#
# Owner: app lead. Other team members: please ask before changing this file,
# because every page depends on it. Charts go in each page file, not here.
# =============================================================================

library(shiny)
library(bslib)
library(dplyr)
library(ggplot2)
library(plotly)


# -----------------------------------------------------------------------------
# 1. Indicator list (for dropdowns)
# -----------------------------------------------------------------------------
# Data dictionary: labels, units, sources, coverage (built by 03_summaries.R)
info <- read.csv("data/indicator_info.csv", stringsAsFactors = FALSE)

year_range <- c(min(info$first_year), max(info$last_year))

# World Bank regions (for region filters)
regions <- c("East Asia & Pacific", "Europe & Central Asia",
             "Latin America & Caribbean",
             "Middle East, North Africa, Afghanistan & Pakistan",
             "North America", "South Asia", "Sub-Saharan Africa")

# "infant_mort" -> "Infant mortality"
var_label <- function(var) info$label[match(var, info$variable)]

# Dropdown choices grouped by theme, e.g. list(Health = c("Life expectancy" = "life_expect", ...))
indicator_choices <- function(variables = info$variable) {
  rows <- info[info$variable %in% variables, ]
  split(setNames(rows$variable, rows$label), rows$theme)
}

# Font used inside every plotly chart, matching the site's text font (Inter,
# set in app.R's theme). Use it with  %>% layout(font = chart_font)
chart_font <- list(family = "Inter, -apple-system, 'Segoe UI', sans-serif",
                   color = "#2b2d31")

# Colour-by options shown in dropdowns: label -> column name
colour_options <- c("Income group" = "income", "Continent" = "continent")


# -----------------------------------------------------------------------------
# 2. Placeholders (replaced by real charts and tables as pages are built)
# -----------------------------------------------------------------------------

# Grey dashed box marking where a chart or table will go
placeholder <- function(label, height = "300px") {
  div(
    class = "d-flex align-items-center justify-content-center text-muted text-center p-3",
    style = paste0("height:", height, "; border:2px dashed #c8c7c1;",
                   "border-radius:8px; background:#f7f7f5;"),
    label
  )
}


# -----------------------------------------------------------------------------
# 3. Shared controls
# -----------------------------------------------------------------------------

# Which years to use and how to turn them into one value per country
year_controls <- function(ns, value = c(2010, 2019)) {
  tagList(
    sliderInput(ns("years"), "Years", min = year_range[1], max = year_range[2],
                value = value, step = 1, sep = ""),
    radioButtons(ns("method"), "One value per country",
                 choices = c("Average over the years" = "average",
                             "Latest available year" = "latest"))
  )
}



# -----------------------------------------------------------------------------
# 4. Story navigation
# -----------------------------------------------------------------------------
# The story pages are meant to be read in order (see app.R). Each one ends
# with a "Next ->" button, and each scatter figure has an "Explore this
# yourself" link that opens the Explorer with the same two indicators.
# parent_session is the app's main session (passed in from app.R): a module's
# own session can't see the navbar or the Explorer, which belong to the main app.

# End-of-chapter card: "Next chapter" + the next page's name, as a big link
next_button <- function(ns, label) {
  div(class = "next-chapter mt-4 mb-5",
      actionLink(ns("next_page"),
                 div(span(class = "next-kicker", "Next chapter"),
                     div(class = "next-title", label, " ", icon("arrow-right")))))
}

go_to_next <- function(input, parent_session, page) {
  observeEvent(input$next_page, nav_select("main_nav", page, session = parent_session))
}

# Open the Explorer with x and y preselected
open_in_explorer <- function(parent_session, x, y) {
  updateSelectInput(parent_session, "explorer-x", selected = x)
  updateSelectInput(parent_session, "explorer-y", selected = y)
  nav_select("main_nav", "explorer", session = parent_session)
}


# -----------------------------------------------------------------------------
# 5. Drafts: hide unfinished work from visitors
# -----------------------------------------------------------------------------
# Figures without a chart, and page questions, takeaways and captions that are
# still "TODO", are hidden on the website. Set show_drafts <- TRUE while you
# work to see them (grey boxes and TODO text), then set it back to FALSE.
show_drafts <- FALSE

# Is this text still a placeholder? ("TODO: ...", "Q2: TODO ...", empty)
is_draft <- function(text) {
  is.null(text) || !nzchar(trimws(text)) || grepl("^[[:space:]]*(Q[0-9]+:[[:space:]]*)?TODO", text)
}

# Remove a trailing " TODO" reminder from a caption before showing it
clean_text <- function(text) {
  if (show_drafts) return(text)
  if (is_draft(text)) return(NULL)
  sub("[[:space:]]*TODO[.]?[[:space:]]*$", "", text)
}


# -----------------------------------------------------------------------------
# 6. Chapters: number, icon and one-line finding for each story page
# -----------------------------------------------------------------------------
# Used by the chapter header on every story page and the chapter cards on Home.
# Names are the nav_panel values in app.R. Icons are Font Awesome names
# (built into Shiny: icon("coins")). `teaser` is shown on the Home card and,
# until the page owner writes a page question, under the chapter title.
chapters <- list(
  wealth       = list(n = 1, title = "Wealth", icon = "coins",
                      teaser = "Richer countries live much longer, but the gains level off."),
  inequality   = list(n = 2, title = "Inequality", icon = "scale-unbalanced",
                      teaser = "More unequal countries lose more children, except among the poorest."),
  spending     = list(n = 3, title = "Public Spending", icon = "landmark",
                      teaser = "Inequality after taxes and transfers, not before, goes with child deaths."),
  wellbeing    = list(n = 4, title = "Wellbeing", icon = "face-smile",
                      teaser = "Countries with more equal healthcare report higher happiness."),
  institutions = list(n = 5, title = "Institutions", icon = "building-columns",
                      teaser = "Where healthcare reaches everyone, far fewer children die."),
  over_time    = list(n = 6, title = "Over Time", icon = "clock-rotate-left",
                      teaser = "Links we see between countries mostly vanish when countries change."),
  expectations = list(n = 7, title = "Beating Expectations", icon = "medal",
                      teaser = "Some countries live years longer than their income predicts."),
  forecast     = list(n = 8, title = "Forecast & Models", icon = "chart-line",
                      teaser = "At current trends, the rich-poor gap in child deaths is still 13x in 2035.")
)


# -----------------------------------------------------------------------------
# 7. Footer, shown at the bottom of every page (app.R: page_navbar(footer = ))
# -----------------------------------------------------------------------------
site_footer <- function() {
  tags$footer(
    class = "site-footer",
    div(class = "container-lg", style = "max-width: 1100px;",
      layout_columns(
        col_widths = c(5, 4, 3),
        div(tags$b("Beyond Wealth"),
            p("What makes some countries healthier, better educated and happier than ",
              "others, beyond how rich they are?")),
        div(tags$b("Data"),
            p("World Bank World Development Indicators · SWIID (Solt) · ",
              "World Happiness Report · V-Dem")),
        div(tags$b("Team 4"),
            p("Kweku · Tornike · Jacob"),
            tags$a(href = "https://github.com/zferdous2026/Team4_sec4_Jacob_Kweko_Tuniko",
                   target = "_blank", icon("github"), " Code on GitHub"))
      ),
      p(class = "footer-note",
        "All results show associations between countries, not causes. ",
        "Built with help from Claude, an AI assistant by Anthropic (see About us).")
    )
  )
}
