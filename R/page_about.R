# page_about.R
# =============================================================================
# Data & Methods: where the data comes from, how it was processed, how to
# read our numbers, how complete each indicator is, the project's limits,
# background reading, and the data to download.
# Owner: TBD
#
# ## Notes for the team
# - Source and indicator facts are read from data/indicator_info.csv, so they
#   update themselves when the data pipeline (data-raw/) is re-run.
# - Background reading and the SWIID citation were checked against their
#   publishers' records (Dec 2026): authors, years, titles, volumes and pages.
# - The two illustrations are in www/img/ (pipeline.svg, correlation.svg).
# =============================================================================

source_colours <- c("World Bank" = "#1c5cab", "SWIID" = "#3987e5",
                    "World Happiness Report" = "#eda100", "V-Dem" = "#0d366b")

# One card per data source. `what` is written by hand; the numbers come from
# the indicator dictionary.
data_sources <- list(
  list(source = "World Bank", icon = "earth-americas",
       name = "World Development Indicators",
       what = "Income, health, schooling, government spending, aid and population.",
       cite = "World Bank, World Development Indicators, via the WDI R package.",
       link = "https://databank.worldbank.org/source/world-development-indicators"),
  list(source = "SWIID", icon = "scale-unbalanced",
       name = "Standardized World Income Inequality Database",
       what = "Income inequality (Gini) before and after taxes and transfers, comparable across countries.",
       cite = "Solt, F. (2020). Measuring income inequality across countries and over time: the Standardized World Income Inequality Database. Social Science Quarterly, 101(3), 1183–1199.",
       link = "https://fsolt.org/swiid/"),
  list(source = "World Happiness Report", icon = "face-smile",
       name = "World Happiness Report 2026",
       what = "Life evaluation: how people rate their lives on a 0-10 ladder (Gallup World Poll).",
       cite = "World Happiness Report 2026, data for Figure 2.1.",
       link = "https://worldhappiness.report/"),
  list(source = "V-Dem", icon = "landmark",
       name = "Varieties of Democracy",
       what = "Democracy, corruption, and how equally healthcare and schooling reach people.",
       cite = "V-Dem Project, dataset v16, via the vdemdata R package.",
       link = "https://www.v-dem.net/")
)

source_card <- function(s) {
  rows <- info[info$source == s$source, ]
  div(class = "source-card", style = paste0("border-top-color: ", source_colours[[s$source]], ";"),
      div(class = "feature-icon", icon(s$icon)),
      h5(s$name),
      p(s$what),
      p(class = "source-facts",
        paste0(nrow(rows), if (nrow(rows) == 1) " indicator" else " indicators", " · ",
               max(rows$n_countries), " countries · ",
               min(rows$first_year), "–", max(rows$last_year))),
      p(class = "source-cite", s$cite, " ",
        tags$a(href = s$link, target = "_blank", "Website")))
}

# "How to read our numbers": one small card per idea
explain_card <- function(title, text) {
  div(class = "explain-card", h5(title), p(text))
}

# Coverage chart: share of country-years with data in the 2010s, per indicator
coverage_chart <- function() {
  data <- info %>%
    mutate(label = reorder(label, coverage_2010s),
           tip = paste0("<b>", label, "</b>",
                        "<br>Source: ", source,
                        "<br>Data for ", round(coverage_2010s), "% of country-years in the 2010s",
                        "<br>", n_countries, " countries, ", first_year, "–", last_year))

  ggplot(data, aes(x = coverage_2010s, y = label, fill = source, text = tip)) +
    geom_col(width = 0.7) +
    scale_fill_manual(values = source_colours, name = NULL) +
    scale_x_continuous(limits = c(0, 100), breaks = seq(0, 100, 25),
                       labels = function(x) paste0(x, "%")) +
    labs(x = "Share of country-years with data, 2010-2019", y = NULL) +
    theme_minimal(base_size = 12) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank())
}

aboutUI <- function(id) {
  ns <- NS(id)

  div(
    class = "container-lg py-4", style = "max-width: 1000px;",

    # Header band, like the story pages
    div(class = "chapter-band",
        div(class = "chapter-text",
            span(class = "chapter-kicker", "Data & Methods"),
            h1("Where the numbers come from"),
            p(class = "chapter-question",
              "Four open datasets, 217 countries, 1960 to 2025: how we cleaned them, how ",
              "to read our numbers, and what they can and cannot tell us.")),
        div(class = "chapter-icon", icon("database"))),

    h3(class = "section-title", "Four open datasets"),
    div(class = "source-grid", lapply(data_sources, source_card)),

    h3(class = "section-title", "From raw data to the website"),
    div(class = "pipeline", tags$img(src = "img/pipeline.svg", alt = "Data pipeline diagram")),
    p(class = "text-muted small",
      "Each step is a script in the project's data-raw folder; the forecasting models are ",
      "trained once in a notebook and saved, so the website only reads their results."),

    h3(class = "section-title", "How to read our numbers"),
    div(class = "pipeline", tags$img(src = "img/correlation.svg",
                                     alt = "Examples of correlations close to +1, 0 and -1")),
    div(class = "explain-grid",
      explain_card("r (Spearman correlation)",
        "How strongly two measures move together across countries, from −1 to +1. It compares rankings, so a few extreme countries can't drive it. Around 0.2 is weak, 0.4 moderate, 0.6 and above strong."),
      explain_card("At similar income levels",
        "The same correlation after removing what GDP per capita explains in both measures. If a link survives this, it is not just because rich countries do better on everything."),
      explain_card("Decade averages",
        "Each country gets one value per decade: the average of the years with data. This fills gaps (inequality isn't measured every year) and smooths out one-off years."),
      explain_card("Expected from income",
        "What a country's GDP per capita predicts, from a straight line fitted across all countries. Beating expectations means doing better than that line."),
      explain_card("Over time",
        "Changes between the 2000s and 2010s averages. If a link between countries is real, countries that change one thing should, on average, see the other change too."),
      explain_card("Forecasts",
        "Models trained on data up to 2014, tested on what happened by 2019, and only then used to project to 2035. The bands show the range of likely values.")
    ),

    h3(class = "section-title", "How complete is the data?"),
    p("Most indicators cover nearly every country, but some (test scores, literacy, the ",
      "World Bank Gini) are measured only every few years, so decade averages rest on few values."),
    plotlyOutput(ns("coverage"), height = "auto"),

    h3(class = "section-title", "All 31 indicators"),
    div(class = "table-responsive indicator-table", tableOutput(ns("indicators"))),

    h3(class = "section-title", "What these numbers can't tell us"),
    tags$ul(class = "limits",
      tags$li(tags$b("Links, not causes. "),
              "Every result compares countries. Countries that share healthcare more equally may differ in many other ways too."),
      tags$li(tags$b("Ten years is short. "),
              "The over-time test only compares the 2000s with the 2010s; slow-moving institutions may need decades to show their effect."),
      tags$li(tags$b("Data quality varies. "),
              "Inequality, institutions and test scores are estimates, often weakest in the poorest countries."),
      tags$li(tags$b("Fixed groups. "),
              "Countries are grouped by today's World Bank income groups and regions for every year."),
      tags$li(tags$b("Small states left out "),
              "of 'expected from income' (under 1 million people), because their values are noisy."),
      tags$li(tags$b("Results hold up to some checks. "),
              "Using the World Bank Gini instead of SWIID gives the same pattern (inequality vs infant mortality: r = 0.45 vs 0.60); part of the inequality link is HIV (0.46 falls to 0.28 once HIV is accounted for).")
    ),

    h3(class = "section-title", "Background reading"),
    tags$ul(class = "limits",
      # HTML() keeps italics and punctuation together (no stray spaces)
      tags$li(HTML("Preston, S. H. (1975). The changing relation between mortality and level of economic development. <i>Population Studies</i>, 29(2), 231&ndash;248. The 'Preston curve' on our Wealth page.")),
      tags$li(HTML("Wilkinson, R. &amp; Pickett, K. (2009). <i>The Spirit Level: Why More Equal Societies Almost Always Do Better</i>. London: Allen Lane. The argument that inequality itself harms health.")),
      tags$li(HTML("Deaton, A. (2003). Health, inequality, and economic development. <i>Journal of Economic Literature</i>, 41(1), 113&ndash;158. A critical review of that argument."))
    ),

    h3(class = "section-title", "Download the data"),
    p("The cleaned data used on this site, free to reuse with credit to the original sources above."),
    div(class = "download-row",
        downloadButton(ns("dl_yearly"), "Every country, every year (CSV)", class = "btn-primary"),
        downloadButton(ns("dl_decades"), "Decade averages (CSV)", class = "btn-outline-primary"),
        downloadButton(ns("dl_dictionary"), "Indicator dictionary (CSV)", class = "btn-outline-primary"))
  )
}

aboutServer <- function(id) {
  moduleServer(id, function(input, output, session) {

    output$coverage <- renderPlotly({
      ggplotly(coverage_chart(), tooltip = "text", height = 720) %>%
        layout(legend = list(orientation = "h", x = 0, y = 1.06), font = chart_font) %>%
        config(displayModeBar = FALSE)
    })

    output$indicators <- renderTable({
      info %>%
        arrange(theme, label) %>%
        transmute(Theme = theme, Indicator = label, `Column name` = variable, Unit = unit,
                  Source = source, Years = paste0(first_year, "–", last_year),
                  Countries = n_countries,
                  `Data in 2010s` = paste0(round(coverage_2010s), "%"))
    }, striped = TRUE, hover = TRUE, spacing = "s", width = "100%")

    output$dl_yearly <- downloadHandler(
      filename = "beyond_wealth_country_year.csv",
      content = function(file) file.copy("data/wdi_clean.csv", file)
    )
    output$dl_decades <- downloadHandler(
      filename = "beyond_wealth_decade_averages.csv",
      content = function(file) write.csv(readRDS("data/country_period.rds"), file, row.names = FALSE)
    )
    output$dl_dictionary <- downloadHandler(
      filename = "beyond_wealth_indicators.csv",
      content = function(file) file.copy("data/indicator_info.csv", file)
    )
  })
}
