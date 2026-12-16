# Bootstrap analysis of macroeconomic indicators

*[Llegeix-ho en català](README-catalan.md)*

Can a country's **unemployment rate** be explained by its **GDP per capita** and
its **inflation rate**? This project fits a linear regression on World Bank data
for 132 countries in 2019. It then tests how robust the estimated coefficients
are with **non-parametric** and **parametric bootstrap** (5000 replicates each).

$$
\text{unemployment} = \beta_0 + \beta_1\,\text{GDP per capita} + \beta_2\,\text{inflation} + \varepsilon
$$

Originally developed as a university project for the *Anàlisi de Dades
Complexes* course (BSc in Computational Mathematics and Data Analytics,
Universitat Autònoma de Barcelona, 2025–2026).

📄 **[Full report (R Markdown)](analysis/report.md)**
## Key results

| Method | Term | Estimate | Bias | Std. error | 95% CI |
|---|---|--:|--:|--:|---|
| Non-parametric | GDP per capita, k$ (β₁) | −0.0437 | 0.0009 | 0.0132 | [−0.0693, −0.0179] |
| Non-parametric | Inflation (β₂) | 0.0048 | 0.0351 | 0.0650 | [−0.0052, 0.2129] |
| Parametric | GDP per capita, k$ (β₁) | −0.0437 | 0.0002 | 0.0163 | [−0.0750, −0.0116] |
| Parametric | Inflation (β₂) | 0.0048 | 0.0003 | 0.0195 | [−0.0330, 0.0433] |

- **GDP per capita has a robust negative association with unemployment.** An
  extra 1000 international $ per person goes with roughly 0.01–0.07 fewer
  percentage points of unemployment, and both bootstrap intervals exclude zero.
- **Inflation has no detectable effect.** Both intervals contain zero. The
  non-parametric bootstrap distribution is bimodal because a single extreme
  observation (Zimbabwe, 255% inflation) drives the slope depending on whether
  it is resampled.
- **The model explains little** (adjusted R² ≈ 0.04): unemployment depends on
  many factors beyond these two indicators.

![Bootstrap distributions](results/figures/bootstrap_distributions.png)

![Bootstrap confidence intervals](results/figures/confidence_intervals.png)

## Methods

- **Non-parametric bootstrap (case resampling):** resample countries with
  replacement and refit. No distributional assumption, and each country keeps
  its own (GDP, unemployment, inflation) triple.
- **Parametric bootstrap:** keep the predictors fixed and simulate new
  responses as fitted values + N(0, σ̂²) errors, then refit.
- For each coefficient: bootstrap bias, standard error and 95% percentile
  confidence interval.

## Project structure

```
├── R/                     # reusable functions
│   ├── data.R             #   load and reshape World Bank CSVs, build dataset
│   ├── bootstrap.R        #   non-parametric / parametric bootstrap, summaries
│   └── plots.R            #   ggplot2 figures
├── analysis/
│   ├── main.R             # full pipeline -> results/
│   ├── report.Rmd         # report source
│   └── report.md          # rendered report (GitHub-friendly)
├── data/raw/              # original World Bank downloads (untouched)
│   ├── gdp/
│   ├── inflation/
│   └── unemployment/
├── results/
│   ├── figures/           # PNG figures
│   └── tables/            # dataset, OLS coefficients, bootstrap summary (CSV)
├── renv.lock              # pinned package versions
└── bootstrap-macroeconomic.Rproj
```

## Reproducing the analysis

Requirements: R ≥ 4.1 and, to render the report,
[pandoc](https://pandoc.org/installing.html) (bundled with RStudio).

```r
# 1. Install the exact package versions (run from the project root)
install.packages("renv")
renv::restore()
```

```bash
# 2. Run the pipeline: writes tables and figures to results/
Rscript analysis/main.R

# 3. Render the report to analysis/report.md
Rscript -e 'rmarkdown::render("analysis/report.Rmd")'
```

All randomness is seeded (`set.seed(123)`), so results are reproducible.

## Data

World Bank, *World Development Indicators* (downloaded in December 2026):

- [GDP per capita, PPP (constant 2021 international $)](https://data.worldbank.org/indicator/NY.GDP.PCAP.PP.KD) — `NY.GDP.PCAP.PP.KD`
- [Unemployment, total (% of total labor force) (national estimate)](https://data.worldbank.org/indicator/SL.UEM.TOTL.NE.ZS) — `SL.UEM.TOTL.NE.ZS`
- [Inflation, consumer prices (annual %)](https://data.worldbank.org/indicator/FP.CPI.TOTL.ZG) — `FP.CPI.TOTL.ZG`

Year 2019 is used: it is recent, has good country coverage and comes before
COVID-19. Regional and income aggregates ("World", "Euro area", …) are removed,
and so is every country with a missing value.

The data are licensed under [CC BY 4.0](https://datacatalog.worldbank.org/public-licenses#cc-by)
by The World Bank.

## Authors

- Oriol Figueras Ollé
- Miguel Arlindo Correia Salgueiro

## License

Code released under the [MIT License](LICENSE). The data keep their original
CC BY 4.0 license.
