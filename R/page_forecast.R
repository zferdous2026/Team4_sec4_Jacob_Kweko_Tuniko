# page_forecast.R
# =============================================================================
# Forecast & Models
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
# ## Data
#   models are trained in analysis/forecast.Rmd, never in the app; save
#   results to data/ with saveRDS() and draw them here. group_trends.rds and
#   wdi_clean.rds have the yearly series.
#
# ## Method ladder (keep this: it's the technical side of the project)
# | Level | Model | Package | Idea |
# |---|---|---|---|
# | 0 | Drift (straight-line trend) | fable | Baseline every model must beat |
# | 1 | ETS, ARIMA | fable | Classic time-series models, one per country/group |
# | 2 | Random forest / XGBoost, one GLOBAL model | ranger / xgboost | Trained on all countries at once |
# | 3 | Neural ODE (stretch) | torch (R) | Learns dy/dt = f(y, covariates) as a small neural network |
#
# Rules: back-test (train to 2014, predict 2015-2019) and report every model,
# including the losers; always show uncertainty bands; forecasts are not causal.
#
# Chart ideas (write them here with plot = function(d) {...}; load the saved
# results once at the top of this file, e.g.
# forecast_results <- readRDS("data/forecast_results.rds")):
# - Forecast fan: history as a solid line, forecast dashed, 80% / 95% bands
#   as two shades (geom_ribbon), one colour per income group or model.
# - Model comparison: back-test error (MAE) per model as sorted bars, the
#   drift baseline marked with a dashed line.
# - Variable importance: one bar per predictor, sorted.
# =============================================================================

# Data (loaded once) ------------------------------------------------------------
# Model results saved by analysis/forecast.Rmd: the app only draws them.
forecast_results <- readRDS("data/forecast_results.rds")

# History for the fan chart: median under-5 mortality per income group, years
# where at least half the group reported (the same series the models used)
forecast_history <- readRDS("data/group_trends.rds") %>%
  filter(group_type == "Income group", variable == "under5_mort",
         pct_reporting >= 50, year >= 1990) %>%
  transmute(group, year, value = median)

forecast_colours <- c("Low income" = "#86b6ef", "Lower middle income" = "#3987e5",
                      "Upper middle income" = "#1c5cab", "High income" = "#0d366b")

# Figure 1: forecast fan chart -------------------------------------------------
# Solid line = history (1990-2024), dashed = ETS forecast to 2035, shaded =
# 80% (darker) and 95% (lighter) prediction intervals. Log scale: the groups
# differ more than tenfold.
fan_chart <- function() {
  # Legend order = line order: low income at the top
  order <- names(forecast_colours)
  fc <- forecast_results$group_forecast %>%
    mutate(tip = paste0("<b>", group, ", ", year, " (forecast)</b>",
                        "<br>", round(mean, 1), " per 1,000",
                        "<br>95% range: ", round(lo95, 1), " to ", round(hi95, 1)),
           group = factor(group, levels = order))
  hist <- forecast_history %>%
    mutate(tip = paste0("<b>", group, ", ", year, "</b><br>", round(value, 1), " per 1,000"),
           group = factor(group, levels = order))

  ggplot() +
    geom_ribbon(data = fc, aes(x = year, ymin = lo95, ymax = hi95, fill = group), alpha = 0.15) +
    geom_ribbon(data = fc, aes(x = year, ymin = lo80, ymax = hi80, fill = group), alpha = 0.3) +
    geom_line(data = hist, aes(x = year, y = value, colour = group), linewidth = 1) +
    geom_line(data = fc, aes(x = year, y = mean, colour = group), linewidth = 1, linetype = "dashed") +
    suppressWarnings(geom_point(data = hist, aes(x = year, y = value, colour = group, text = tip),
                                size = 0.8, alpha = 0)) +
    suppressWarnings(geom_point(data = fc, aes(x = year, y = mean, colour = group, text = tip),
                                size = 0.8, alpha = 0)) +
    geom_vline(xintercept = 2024.5, colour = "grey70", linetype = "dotted") +
    scale_colour_manual(values = forecast_colours, name = NULL) +
    scale_fill_manual(values = forecast_colours, guide = "none") +
    scale_y_log10() +
    labs(x = NULL, y = "Under-5 mortality per 1,000 (median, log scale)") +
    theme_minimal(base_size = 12) +
    theme(panel.grid.minor = element_blank())
}

# Figure 2: which model predicts best? -----------------------------------------
# Back-test: every model trained on data up to 2014, then asked to predict
# 2019; MAE = average error in deaths per 1,000 (lower = better). Drift (just
# continuing the past trend) is the baseline every model has to beat.
model_names <- c(ets = "ETS (exponential smoothing)", arima = "ARIMA",
                 drift = "Drift (baseline: continue the trend)",
                 global_rf = "Random forest (one model, all countries)")

model_chart <- function() {
  data <- forecast_results$backtest %>%
    mutate(name = reorder(unname(model_names[model]), -MAE),
           kind = if_else(model == "drift", "Baseline", "Model"),
           tip = paste0("<b>", name, "</b>",
                        "<br>Average error: ", sprintf("%.2f", MAE), " deaths per 1,000",
                        "<br>Average % error: ", sprintf("%.1f", MAPE), "%",
                        "<br>", countries, " countries"))

  ggplot(data, aes(x = MAE, y = name, fill = kind, text = tip)) +
    geom_col(width = 0.6) +
    geom_text(aes(label = sprintf("%.2f", MAE)), hjust = -0.2, size = 3.8) +
    scale_fill_manual(values = c(Baseline = "#c8c7c1", Model = "#1c5cab"), guide = "none") +
    scale_x_continuous(limits = c(0, max(data$MAE) * 1.2)) +
    labs(x = "Average error predicting 2019 (deaths per 1,000; lower = better)", y = NULL) +
    theme_minimal(base_size = 12) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank())
}

# Figure 3: what predicts which countries improve fastest? ---------------------
# A random forest predicting each country's % fall in child mortality (2000s to
# 2010s) from its 2000s situation. Permutation importance: how much worse the
# predictions get when one input is shuffled. Bigger = the model relies on it.
predictor_names <- c(under5_mort_2000s = "Child mortality in the 2000s",
                     aid_received_gni_2000s = "Aid received",
                     gdp_per_capita_2000s = "GDP per capita",
                     health_equality_2000s = "Health equality",
                     edc_spending_2000s = "Education spending",
                     health_spend_2000s = "Health spending",
                     hiv_prev_2000s = "HIV prevalence",
                     swiid_gini_2000s = "Inequality (Gini)")

importance_chart <- function() {
  data <- forecast_results$importance %>%
    mutate(name = reorder(unname(predictor_names[predictor]), importance),
           tip = paste0("<b>", name, "</b><br>Importance: ", round(importance, 1)))

  ggplot(data, aes(x = importance, y = name, text = tip)) +
    geom_col(fill = "#3987e5", width = 0.6) +
    geom_vline(xintercept = 0, colour = "grey50") +
    labs(x = "Importance (increase in prediction error when shuffled)", y = NULL) +
    theme_minimal(base_size = 12) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank())
}

forecast_figures <- list(
  list(
    id = "1", title = "At current trends, poor countries' child mortality is still 13 times higher in 2035",
    stat = "2035: 54 vs 4 per 1,000",
    chart = "Fan chart: median under-5 mortality by income group, 1990-2024 and ETS forecast to 2035",
    plot = function(d) fan_chart(),
    height = "480px",
    caption = "This graph shows historical trends and projected under-5 mortality rates from 1990 to 2035 across four national income groups. When analyzing the trajectory of the four lines, we can see that although child mortality has decreased across all income groups, a considerable disparity persists between low-income and high-income countries. Based on current trends, low-income countries are projected to experience approximately 54 deaths per 1,000 live births in 2035, compared to 4 in high-income countries. We can also observe greater uncertainty in projections for low-income countries. These projections suggest that despite global improvements in healthcare outcomes, substantial disparities in child mortality associated with differences in national wealth are likely to persist."
  ),
  list(
    id = "2", title = "The simplest forecasting models predicted best; machine learning did worst",
    stat = "Best: ETS, error 2.30",
    chart = "Bars: back-test error (MAE) predicting 2019, trained on data up to 2014",
    plot = function(d) model_chart(),
    height = "320px",
    caption = "This graph shows the predictive accuracy of four different forecasting models used to estimate under-5 mortality rates across 158 countries. Each model was trained using data up to 2014 to predict child mortality rates in 2019. When analyzing the lengths of the bars, we can see that the exponential smoothing model (ETS) produced the lowest average prediction error of 2.30 deaths per 1,000 live births, while the random forest model produced the highest error of 3.26. We can also observe that the ARIMA and drift models performed relatively similarly. This indicates that more complex forecasting models do not necessarily produce more accurate predictions, particularly when historical data is limited.

"
  ),
  list(
    id = "3", title = "Starting point, aid and income predict improvement; inequality does not",
    stat = "Model R\u00b2 = 0.08 (weak)",
    chart = "Bars: random forest permutation importance for the % fall in child mortality, 2000s to 2010s",
    plot = function(d) importance_chart(),
    height = "360px",
    caption = "This graph shows the relative importance of various socioeconomic factors in predicting reductions in under-5 mortality rates between the 2000s and the 2010s. When analyzing the lengths of the bars, we can see that initial child mortality rates, foreign aid received, and GDP per capita have the greatest predictive importance. Healthcare equality also contributes to the model’s predictions, while income inequality contributes almost nothing. However, the model only explains 8% of the variation in child mortality improvements across countries. This suggests that although income inequality is associated with disparities in health outcomes across countries, it is not necessarily a reliable predictor of improvements in those outcomes over time.

"
  )
)

forecastUI <- function(id) {
  story_page(
    id, "Forecast & Models",
    "TODO: the question this page answers",
    "TODO: the answer in one sentence",
    forecast_figures, next_label = "Conclusion"
  )
}

forecastServer <- function(id, parent_session) {
  story_server(id, forecast_figures, parent_session, next_page = "conclusion")
}
