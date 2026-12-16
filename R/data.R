# Data loading and preparation -------------------------------------------------
#
# The raw files are the World Bank "World Development Indicators" CSV exports
# (one file per indicator, one column per year). The first 4 lines of each file
# are metadata, so they are skipped.

YEAR_COLUMNS <- "^[0-9]{4}$"

#' Read a World Bank indicator CSV and reshape it to long format.
#'
#' @param path Path to the `API_*.csv` file.
#' @param value_name Name of the column that will hold the indicator values.
#' @return A tibble with columns `country`, `iso3`, `year` and `value_name`.
read_wb_indicator <- function(path, value_name) {
  readr::read_csv(path, skip = 4, show_col_types = FALSE, name_repair = "unique_quiet") |>
    dplyr::select(
      country = `Country Name`,
      iso3 = `Country Code`,
      dplyr::matches(YEAR_COLUMNS)
    ) |>
    tidyr::pivot_longer(
      cols = dplyr::matches(YEAR_COLUMNS),
      names_to = "year",
      names_transform = as.integer,
      values_to = value_name,
      values_transform = as.numeric
    )
}

#' Find a World Bank data file inside an indicator folder.
#'
#' @param dir Indicator folder.
#' @param prefix `"API_"` for the data file, `"Metadata_Country_"` for the
#'   country metadata.
find_wb_file <- function(dir, prefix = "API_") {
  file <- list.files(dir, pattern = paste0("^", prefix, ".*\\.csv$"), full.names = TRUE)
  if (length(file) != 1) {
    stop("Expected exactly one ", prefix, "*.csv file in ", dir, call. = FALSE)
  }
  file
}

#' ISO3 codes of real countries.
#'
#' The World Bank files also contain aggregates ("World", "Euro area",
#' "High income", ...). In the country metadata these have no `Region`.
read_country_codes <- function(dir) {
  readr::read_csv(find_wb_file(dir, "Metadata_Country_"),
                  show_col_types = FALSE, name_repair = "unique_quiet") |>
    dplyr::filter(!is.na(Region)) |>
    dplyr::pull(`Country Code`)
}

#' Build the analysis dataset for a given year.
#'
#' Joins GDP per capita (PPP), unemployment and inflation by country and year,
#' keeps a single year, removes regional and income aggregates and drops every
#' country with a missing value.
#' GDP is also expressed in thousands of international dollars so that its
#' regression coefficient reads as "per 1000 $ increase".
#'
#' @param raw_dir Folder containing the `gdp/`, `unemployment/` and
#'   `inflation/` sub-folders.
#' @param year Year to analyse.
build_dataset <- function(raw_dir = "data/raw", year = 2019) {
  gdp <- read_wb_indicator(find_wb_file(file.path(raw_dir, "gdp")), "gdp_pc_ppp")
  unemployment <- read_wb_indicator(
    find_wb_file(file.path(raw_dir, "unemployment")), "unemployment"
  )
  inflation <- read_wb_indicator(find_wb_file(file.path(raw_dir, "inflation")), "inflation")

  keys <- c("country", "iso3", "year")
  target_year <- year
  countries <- read_country_codes(file.path(raw_dir, "gdp"))

  gdp |>
    dplyr::left_join(unemployment, by = keys) |>
    dplyr::left_join(inflation, by = keys) |>
    dplyr::filter(year == target_year, iso3 %in% countries) |>
    tidyr::drop_na(gdp_pc_ppp, unemployment, inflation) |>
    dplyr::mutate(gdp_thousands = gdp_pc_ppp / 1000)
}
