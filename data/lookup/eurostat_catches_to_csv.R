# Builds data/lookup/eurostat_catches.csv from Eurostat fish_ca_main.
#
# Total catches of all species (F00), tonnes live weight, by reporting country
# (flag of the vessel) and FAO major fishing area, 2000 onward. Used only by the
# experimental backcast page as the related indicator for country-years missing
# from the STECF and DCF data calls. Committed as CSV so the site builds without a
# network call, as hicp_eu27.csv is.
#
# Run from the project root: Rscript data/lookup/eurostat_catches_to_csv.R

library(tidyverse)
library(eurostat)

catches_raw <- get_eurostat("fish_ca_main", time_format = "num", cache = FALSE)

# Area "0" is meant to be the all-area total but is zero or missing for some
# country-years (Greece 2018), so the total is rebuilt from the areas themselves.
fao_areas <- c("21", "27", "34", "37", "41", "47", "51")

catches <- catches_raw |>
  filter(species == "F00", unit == "TLW", fishreg %in% fao_areas, !is.na(values)) |>
  mutate(
    country_code = countrycode::countrycode(
      geo, "eurostat", "iso3c", warn = FALSE
    )
  ) |>
  filter(!is.na(country_code)) |>
  transmute(country_code, year = as.integer(TIME_PERIOD), fao_area = fishreg, tonnes = values) |>
  arrange(country_code, year, fao_area)

write_csv(catches, "data/lookup/eurostat_catches.csv")
