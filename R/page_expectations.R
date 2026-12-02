# page_expectations.R
# =============================================================================
# Beating Expectations
# Owner: TBD
#
# ## This page is a blank template: write your own questions and graphs
# 1. Choose the page's question (the second argument of story_page() below)
#    and 2-4 figures, each answering one smaller question.
#    Ideas: docs/question_bank.md     Variables: docs/variables.md
# 2. Work out the answer in a notebook in analysis/ (see analysis/README.md).
# 3. Fill in each figure below:
#      title    the FINDING in one sentence ("Richer countries live longer"),
#               not the variables ("GDP vs life expectancy")
#      chart    what the graph shows (displayed until the real graph exists)
#      caption  2-3 sentences: what the graph shows, the key number, what it means
# 4. Add your chart: paste the ggplot code from your notebook into the figure,
#        plot = function(d) { ggplot(d, aes(...)) + ... }
#    d = 2010s data, one row per country. Any chart type works.
#    Optional: x = "...", y = "..." (adds an "Explore this yourself" link),
#    toggle = "...", exclude = c("LUX", ...).
#    Details and examples: header of R/page_story.R.
# 5. Add or remove figures freely (copy a list(...) block). Then write the
#    takeaway: the page's answer in one sentence.
#
# Working example: R/page_inequality.R (Jacob's figure).
#
# Figure 1 is Jacob's dumbbell chart (FINALExpectedLifeVsActualLife.Rmd),
# rebuilt on data/country_scores.rds.
#
# ## Data
#   data/country_scores.rds: actual vs expected (from log GDP) per country and
#   outcome; score > 0 = better than income predicts. Load it once at the
#   top of this file (scores <- readRDS("data/country_scores.rds")) and use
#   it inside plot = function(d) {...}.
# =============================================================================

# Data: actual vs expected life expectancy per country, 2010s (loaded once).
# expected = what a country's GDP per capita predicts (a straight line of life
# expectancy on log GDP across all countries); score = actual - expected.
# Small states (under 1 million people) are left out: their values are noisy.
life_scores <- readRDS("data/country_scores.rds") %>%
  filter(outcome == "life_expect", !small_state)

# Figure 1: who beats their income, and who falls short (Jacob's) --------------
# From Jacob's FINALExpectedLifeVsActualLife.Rmd (dumbbell chart). Each row is
# a country: the grey dot is the life expectancy its income predicts, the
# coloured dot is the actual one, and the line between them is the gap.
# The 10 biggest over- and underperformers, plus the United States (Jacob's
# notebook always kept the US visible). Uses life_scores, not d.
dumbbell_chart <- function(n = 10, always_show = "United States") {
  colours <- c("Lives longer than income predicts" = "#1c5cab",
               "Lives shorter than income predicts" = "#e2523a")

  top    <- life_scores %>% slice_max(score, n = n)
  bottom <- life_scores %>% slice_min(score, n = n)
  extra  <- life_scores %>% filter(country %in% always_show)

  data <- bind_rows(top, bottom, extra) %>%
    distinct(iso3c, .keep_all = TRUE) %>%
    mutate(
      group = if_else(score >= 0, names(colours)[1], names(colours)[2]),
      # Order rows from biggest overperformer (top) to biggest underperformer
      country = reorder(country, score),
      tip = paste0("<b>", country, "</b>",
                   "<br>Actual: ", round(actual, 1), " years",
                   "<br>Expected from income: ", round(expected, 1), " years",
                   "<br>Difference: ", sprintf("%+.1f", score), " years")
    )

  ggplot(data, aes(y = country)) +
    geom_segment(aes(x = expected, xend = actual, yend = country),
                 colour = "#c8c7c1", linewidth = 1.2) +
    suppressWarnings(geom_point(aes(x = expected, text = tip),
                                colour = "#8a8985", size = 2.5)) +
    suppressWarnings(geom_point(aes(x = actual, colour = group, text = tip), size = 3.2)) +
    scale_colour_manual(values = colours, name = NULL) +
    labs(x = "Life expectancy (years): grey = expected from income, coloured = actual",
         y = NULL) +
    theme_minimal(base_size = 12) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank())
}

expectations_figures <- list(
  list(
    id = "1", title = "Some countries live years longer than their income predicts; others far shorter",
    stat = "Albania +8.4 \u00b7 Nigeria \u221215.3 years",
    chart = "Dumbbell: actual vs expected life expectancy, 10 biggest over- and underperformers and the US, 2010s",
    plot = function(d) dumbbell_chart(),
    height = "620px",
    caption = "This graph shows the differences between actual life expectancy and predicted life expectancy based on national income across selected countries. When analyzing the distance between the data points, we can see that Albania exceeds its predicted life expectancy by 8.4 years, while Nigeria falls below its predicted life expectancy by 15.3 years. We can also observe that despite the United States being an economically prosperous country, its actual life expectancy is 4.8 years lower than predicted. These variations indicate that national wealth alone does not determine health outcomes. This highlights the importance of examining income inequality, as the distribution of a country’s wealth may help explain disparities in healthcare accessibility and life expectancy.

"
  ),
  list(
    id = "2", title = "Q2: TODO (write the finding as a headline)",
    chart = "Fig 2: TODO (which graph, which variables)",
    caption = "TODO: 2-3 sentences."
  ),
  list(
    id = "3", title = "Q3: TODO (write the finding as a headline)",
    chart = "Fig 3: TODO (which graph, which variables)",
    caption = "TODO: 2-3 sentences."
  )
)

expectationsUI <- function(id) {
  story_page(
    id, "Beating Expectations",
    "TODO: the question this page answers",
    "TODO: the answer in one sentence",
    expectations_figures, next_label = "Forecast & Models"
  )
}

expectationsServer <- function(id, parent_session) {
  story_server(id, expectations_figures, parent_session, next_page = "forecast")
}
