# page_conclusion.R
# =============================================================================
# Conclusion: our answer to the central question.
# Owner: everyone
#
# Central question: Beyond national wealth, what is linked to better health,
# education and wellbeing (inequality, public spending or institutions), and
# do these links hold when we follow countries over time?
#
# ## How this page is built
# - The summary chart is calculated here, when the app starts, from the same
#   data as the story pages (2010s averages and 2000s-to-2010s changes), so
#   its numbers always match the data.
# - The text quotes numbers from the story pages. If a page's numbers change,
#   update the text here too.
# - Use association language ("is linked to", "goes with"), never "causes".
# =============================================================================

# Summary chart data ------------------------------------------------------------
# For each explanation, three correlations with under-5 mortality:
#   across countries (2010s), at similar income levels, and over time
#   (change 2000s -> 2010s vs % change in child mortality).
conclusion_levels  <- readRDS("data/country_period.rds") %>%
  filter(period == "2010-2019") %>%
  mutate(redistribution = swiid_gini_mkt - swiid_gini)
conclusion_changes <- readRDS("data/country_change.rds") %>%
  mutate(d_redistribution = (swiid_gini_mkt_2010s - swiid_gini_2010s) -
                            (swiid_gini_mkt_2000s - swiid_gini_2000s))

# Spearman r (NA if fewer than 10 countries)
spearman_r <- function(x, y) {
  ok <- !is.na(x) & !is.na(y)
  if (sum(ok) < 10) return(NA_real_)
  cor(x[ok], y[ok], method = "spearman")
}
# r after removing what GDP per capita explains in both (ranks)
spearman_r_beyond <- function(x, y, gdp) {
  ok <- !is.na(x) & !is.na(y) & !is.na(gdp)
  rx <- resid(lm(rank(x[ok]) ~ rank(gdp[ok])))
  ry <- resid(lm(rank(y[ok]) ~ rank(gdp[ok])))
  cor(rx, ry)
}

# label = what the chart shows; level / change = column names
explanations <- tibble::tribble(
  ~label,                                   ~level,            ~change,
  "Income (GDP per capita)",                "gdp_per_capita",  "pct_gdp_per_capita",
  "Inequality after taxes and transfers",   "swiid_gini",      "d_swiid_gini",
  "Redistribution (taxes and transfers)",   "redistribution",  "d_redistribution",
  "Equal access to healthcare",             "health_equality", "d_health_equality",
  "Equal access to schooling",              "educ_equality",   "d_educ_equality",
  "Health spending",                        "health_spend",    "d_health_spend",
  "Democracy",                              "democracy",       "d_democracy",
  "Corruption",                             "corruption",      "d_corruption"
)

conclusion_summary <- bind_rows(lapply(seq_len(nrow(explanations)), function(i) {
  e <- explanations[i, ]
  u5 <- conclusion_levels$under5_mort
  tibble(
    label = e$label,
    measure = c("Across countries", "At similar income levels", "Over time (2000s to 2010s)"),
    r = c(spearman_r(conclusion_levels[[e$level]], u5),
          # "at similar income" is meaningless for income itself
          if (e$level == "gdp_per_capita") NA_real_
          else spearman_r_beyond(conclusion_levels[[e$level]], u5, conclusion_levels$gdp_per_capita),
          spearman_r(conclusion_changes[[e$change]], conclusion_changes$pct_under5_mort))
  )
}))

summary_chart <- function() {
  colours <- c("Across countries" = "#86b6ef", "At similar income levels" = "#1c5cab",
               "Over time (2000s to 2010s)" = "#eda100")
  data <- conclusion_summary %>%
    filter(!is.na(r)) %>%
    mutate(label = factor(label, levels = rev(explanations$label)),
           measure = factor(measure, levels = names(colours)),
           tip = paste0("<b>", label, "</b><br>", measure, ": r = ", sprintf("%.2f", r)))

  ggplot(data, aes(x = r, y = label)) +
    geom_vline(xintercept = 0, colour = "grey55") +
    # A grey line joins each explanation's three dots, showing how far it moves
    geom_line(aes(group = label), colour = "#d6d6d2", linewidth = 1.2) +
    suppressWarnings(geom_point(aes(colour = measure, text = tip), size = 3.6)) +
    scale_colour_manual(values = colours, name = NULL) +
    scale_x_continuous(limits = c(-1, 1), breaks = seq(-1, 1, 0.5)) +
    labs(x = "Correlation with under-5 mortality (negative = fewer child deaths)", y = NULL) +
    theme_minimal(base_size = 12) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank())
}

# One finding = icon, headline, text, and the chapter it links to
findings <- list(
  list(page = "wealth", icon = "coins", title = "Wealth comes first",
       text = "National income goes with about 72% of the differences in life expectancy between countries. Gains are steepest out of poverty and level off among rich countries."),
  list(page = "institutions", icon = "building-columns", title = "Beyond income, fair sharing matters",
       text = "Where basic healthcare reaches everyone, a median of 5 children per 1,000 die before age five, against 62 where it doesn't, and the link holds at similar income (r = −0.50). Countries that share schooling more equally score higher on tests (0.44), while education spending barely matters (0.06)."),
  list(page = "spending", icon = "landmark", title = "Inequality after taxes, not before",
       text = "Inequality after taxes and transfers goes with more child deaths even at similar income (r = 0.52); inequality before them barely does. Rich countries are not less unequal by nature: their governments redistribute far more."),
  list(page = "wellbeing", icon = "face-smile", title = "Happiness follows income and health",
       text = "Countries with more equal healthcare report higher happiness (r = 0.68), but happiness tracks income so closely that few other factors stand out once income is taken into account."),
  list(page = "over_time", icon = "clock-rotate-left", title = "The links mostly vanish over time",
       text = "Countries that reduced inequality, spent more on health or became more democratic between the 2000s and 2010s did not cut child mortality faster. Economic growth (r = −0.38) and rising secondary schooling (−0.26) did go with faster progress."),
  list(page = "expectations", icon = "medal", title = "Some countries beat their income",
       text = "Albania lives 8.4 years longer than its income predicts; Nigeria 15 years shorter. Sub-Saharan Africa is the only region where most countries fall short, and the United States falls 4.8 years short."),
  list(page = "forecast", icon = "chart-line", title = "The gap will not close soon",
       text = "At current trends, child mortality in low-income countries is still about 13 times the high-income level in 2035. Simple forecasting models predicted best; machine learning did worst.")
)

conclusionUI <- function(id) {
  ns <- NS(id)

  finding_card <- function(f) {
    actionLink(ns(paste0("go_", f$page)), class = "chapter-card",
               div(class = "chapter-card-icon", icon(f$icon)),
               div(h5(f$title), p(f$text)))
  }

  div(
    class = "story-page container-lg py-4", style = "max-width: 960px;",

    div(class = "chapter-band",
        div(class = "chapter-text",
            span(class = "chapter-kicker", "Conclusion"),
            h1("Beyond wealth, what matters?"),
            p(class = "chapter-question",
              "What is linked to better health, education and wellbeing beyond national ",
              "income, and do those links hold when we follow countries over time?")),
        div(class = "chapter-icon", icon("flag-checkered"))),

    div(class = "takeaway",
        span(class = "takeaway-label", "Our answer"),
        "Income matters most. Beyond it, the countries that do best share healthcare, ",
        "schooling and income more fairly. But these links appear between countries, not ",
        "within a decade of change: what went with faster progress was economic growth and more schooling."),

    h3(class = "section-title", "What we found"),
    div(class = "finding-grid", lapply(findings, finding_card)),

    h3(class = "section-title", "Between countries vs over time"),
    card(
      class = "mb-4",
      card_header(
        class = "d-flex justify-content-between align-items-center gap-3",
        div(tags$b("Strong links between countries shrink at similar incomes, and mostly vanish over time")),
        span(class = "figure-stat", "Only growth holds over time")),
      plotlyOutput(ns("summary"), height = "auto"),
      p(class = "figure-caption mt-3 mb-1",
        "Each row is one possible explanation of child mortality. Light blue: its link across ",
        "countries in the 2010s. Dark blue: the same link at similar income levels. Gold: whether ",
        "countries that changed it between the 2000s and 2010s also saw child mortality fall faster. ",
        "Every explanation is strongly linked across countries, and equal healthcare, equal schooling ",
        "and inequality stay linked at similar incomes. Over time, only income growth shows a clear link.")
    ),

    h3(class = "section-title", "How to read this"),
    p("The differences between countries are large and consistent: fairer countries are healthier ",
      "and better educated, even compared with countries of similar income. But a decade of change ",
      "in inequality, spending or democracy did not, on its own, speed up progress. The most likely ",
      "explanation is that the institutions behind fair healthcare and low inequality are built over ",
      "generations, and ten years is too short to see their effect. Our results show links, not ",
      "causes: countries that share more fairly may differ in many other ways too."),

    h3(class = "section-title", "Limitations"),
    tags$ul(class = "limits",
      tags$li("Correlations between countries cannot show cause and effect."),
      tags$li("The over-time test covers only one decade (2000s to 2010s)."),
      tags$li("Inequality, institutions and test scores are estimates, often weakest for the poorest countries."),
      tags$li("Decade averages smooth over years, and some indicators rest on few measurements."),
      tags$li("Part of the inequality link reflects HIV, which hit some very unequal countries hardest."),
      tags$li("Conflict, geography and history, which shape all of these, are not measured.")),
    p(actionLink(ns("go_about"), "More on our data and methods →")),

    h3(class = "section-title", "What we would do next"),
    tags$ul(class = "limits",
      tags$li("Follow countries over longer periods (1990 onwards) to see whether fairer institutions pay off over decades rather than years."),
      tags$li("Study the countries that beat their income, such as Albania and Rwanda, to see what they did."),
      tags$li("Add measures we lack, such as conflict and the quality (not just the amount) of health spending.")),

    div(class = "one-sentence",
        span(class = "takeaway-label", "In one sentence"),
        p("Countries are healthier and better educated mainly because they are richer; beyond wealth, ",
          "the countries that do best share healthcare, schooling and income fairly, but changing ",
          "these within a decade did not, on its own, speed up progress."))
  )
}

# parent_session: the app's main session, so the cards can switch pages
conclusionServer <- function(id, parent_session) {
  moduleServer(id, function(input, output, session) {
    output$summary <- renderPlotly({
      ggplotly(summary_chart(), tooltip = "text", height = 440) %>%
        layout(legend = list(orientation = "h", x = 0, y = 1.1), font = chart_font) %>%
        config(displayModeBar = FALSE)
    })

    go <- function(page) nav_select("main_nav", page, session = parent_session)
    lapply(findings, function(f) observeEvent(input[[paste0("go_", f$page)]], go(f$page)))
    observeEvent(input$go_about, go("about"))
  })
}
