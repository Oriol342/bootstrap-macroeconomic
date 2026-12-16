# Bootstrap analysis of macroeconomic indicators (World Bank, 2019) -----------
#
# Model:  unemployment = b0 + b1 * GDP per capita (k$) + b2 * inflation + e
#
# Run from the project root:
#   Rscript analysis/main.R
#
# Outputs:
#   results/tables/   dataset, OLS coefficients and bootstrap summaries (CSV)
#   results/figures/  data, bootstrap distributions and confidence intervals (PNG)

for (f in list.files("R", pattern = "\\.R$", full.names = TRUE)) source(f)

YEAR <- 2019
B <- 5000
SEED <- 123
FORMULA <- unemployment ~ gdp_thousands + inflation

dir.create("results/tables", recursive = TRUE, showWarnings = FALSE)
dir.create("results/figures", recursive = TRUE, showWarnings = FALSE)

# Data -------------------------------------------------------------------------
data <- build_dataset("data/raw", year = YEAR)
message(sprintf("Countries with complete data in %d: %d", YEAR, nrow(data)))
readr::write_csv(data, sprintf("results/tables/dataset_%d.csv", YEAR))

# Linear model -----------------------------------------------------------------
set.seed(SEED)
model <- lm(FORMULA, data = data)
print(summary(model))
estimates <- coef(model)

ols <- as.data.frame(summary(model)$coefficients)
ols <- cbind(term = rownames(ols), ols, row.names = NULL)
names(ols) <- c("term", "estimate", "std_error", "t_value", "p_value")
readr::write_csv(ols, "results/tables/ols_coefficients.csv")

# Bootstrap --------------------------------------------------------------------
boot_np <- bootstrap_nonparametric(FORMULA, data, B = B)
boot_p <- bootstrap_parametric(model, data, B = B)

summary_table <- rbind(
  cbind(method = "Non-parametric", summarise_bootstrap(boot_np, estimates)),
  cbind(method = "Parametric", summarise_bootstrap(boot_p, estimates))
)
print(summary_table, digits = 4)
readr::write_csv(summary_table, "results/tables/bootstrap_summary.csv")

# Figures ----------------------------------------------------------------------
boot_long <- rbind(
  boot_to_long(boot_np, "Non-parametric"),
  boot_to_long(boot_p, "Parametric")
)

ggplot2::ggsave("results/figures/data.png", plot_data(data),
                width = 8, height = 3.5, dpi = 150, bg = "white")
ggplot2::ggsave("results/figures/bootstrap_distributions.png",
                plot_bootstrap_distributions(boot_long, estimates),
                width = 9, height = 3.5, dpi = 150, bg = "white")
ggplot2::ggsave("results/figures/confidence_intervals.png",
                plot_confidence_intervals(summary_table),
                width = 7, height = 5, dpi = 150, bg = "white")

message("Done. Results written to results/")
