# 05_income_shares.R
# =============================================================================
# Purpose: Download each country's income share by fifth of the population
#          (World Bank), for the Lorenz curves on the Wealth page.
# Output:  data-raw/income_shares.csv  (raw download)
#          data/income_shares.rds      (clean: one row per country per year)
#
# Kept separate from 01-04 because these five shares are only used by one
# chart: they are not in wdi_clean.rds or the dictionary. Run it once from the
# project root; the app only READS data/income_shares.rds (it never downloads).
# Set refresh <- TRUE to download again.
# =============================================================================

if (!requireNamespace("WDI", quietly = TRUE)) install.packages("WDI")
library(WDI)
library(dplyr)

refresh <- FALSE
raw_path <- file.path("data-raw", "income_shares.csv")

# Share of national income received by each fifth (20%) of the population,
# poorest to richest. The five shares add up to about 100.
shares <- c(q1 = "SI.DST.FRST.20",   # poorest 20%
            q2 = "SI.DST.02ND.20",
            q3 = "SI.DST.03RD.20",
            q4 = "SI.DST.04TH.20",
            q5 = "SI.DST.05TH.20")   # richest 20%

# Download one indicator at a time (a single large request sometimes fails),
# trying each up to 3 times, then join them on country and year
download_one <- function(name) {
  for (attempt in 1:3) {
    data <- tryCatch(WDI(country = "all", indicator = shares[name], extra = TRUE),
                     error = function(e) NULL)
    if (!is.null(data) && name %in% names(data)) return(data)
    message("  retrying ", name)
  }
  stop("Could not download ", shares[[name]], ". Check the internet connection and try again.")
}

if (!file.exists(raw_path) || refresh) {
  message("Downloading income shares by quintile")
  parts <- lapply(names(shares), download_one)
  keep <- c("iso3c", "country", "year", "region", "income")
  raw <- Reduce(function(a, b) full_join(a, b[c(keep, setdiff(names(b), names(a)))], by = keep),
                parts)
  write.csv(raw, raw_path, row.names = FALSE)
}

income_shares <- read.csv(raw_path, stringsAsFactors = FALSE) %>%
  # Countries only (no regional aggregates), years with all five shares
  filter(region != "Aggregates", !is.na(iso3c), iso3c != "",
         !is.na(q1), !is.na(q2), !is.na(q3), !is.na(q4), !is.na(q5)) %>%
  transmute(iso3c, country, year = as.integer(year), income, q1, q2, q3, q4, q5) %>%
  arrange(country, year)

saveRDS(income_shares, "data/income_shares.rds")
message("Saved data/income_shares.rds: ", n_distinct(income_shares$iso3c), " countries, ",
        min(income_shares$year), "-", max(income_shares$year))
