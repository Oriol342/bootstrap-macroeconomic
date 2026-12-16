Bootstrap analysis of macroeconomic indicators (2019)
================
Miguel Arlindo Correia Salgueiro · Oriol Figueras Ollé

- [Goal](#goal)
- [Data](#data)
- [Linear model](#linear-model)
- [Bootstrap](#bootstrap)
- [Results](#results)
- [Reproducibility](#reproducibility)

## Goal

Can a country’s **unemployment rate** be explained by its **GDP per
capita** and its **inflation rate**? Cross-country macroeconomic data
are skewed and full of outliers, so instead of relying only on classical
OLS inference we check how robust the estimated coefficients are using
**non-parametric** and **parametric bootstrap** ($B = 5000$ replicates).

$$\text{unemployment}_i = \beta_0 + \beta_1\,\text{GDP}_i + \beta_2\,\text{inflation}_i + \varepsilon_i$$

## Data

Three World Bank *World Development Indicators* series are joined by
country:

| Variable | Indicator | Code |
|----|----|----|
| `gdp_thousands` | GDP per capita, PPP (constant 2021 international \$), divided by 1000 | `NY.GDP.PCAP.PP.KD` |
| `unemployment` | Unemployment, total (% of total labour force, national estimate) | `SL.UEM.TOTL.NE.ZS` |
| `inflation` | Inflation, consumer prices (annual %) | `FP.CPI.TOTL.ZG` |

We use **2019**: the most recent year with many complete observations
that is not distorted by COVID-19. Rows with any missing value are
dropped.

``` r
data <- build_dataset("data/raw", year = 2019)
nrow(data)
```

    ## [1] 132

``` r
summary(data[, c("gdp_thousands", "unemployment", "inflation")])
```

    ##  gdp_thousands      unemployment      inflation      
    ##  Min.   :  1.605   Min.   : 0.100   Min.   : -3.233  
    ##  1st Qu.: 11.304   1st Qu.: 3.499   1st Qu.:  0.726  
    ##  Median : 21.496   Median : 5.257   Median :  1.896  
    ##  Mean   : 30.778   Mean   : 6.890   Mean   :  5.169  
    ##  3rd Qu.: 44.797   3rd Qu.: 9.031   3rd Qu.:  3.341  
    ##  Max.   :133.454   Max.   :28.468   Max.   :255.305

<figure>
<img src="report_files/figure-gfm/plot-data-1.png"
alt="Unemployment against each predictor (one point per row of the dataset, OLS line in black)." />
<figcaption aria-hidden="true">Unemployment against each predictor (one
point per row of the dataset, OLS line in black).</figcaption>
</figure>

## Linear model

``` r
set.seed(123)
formula <- unemployment ~ gdp_thousands + inflation
model <- lm(formula, data = data)
summary(model)
```

    ## 
    ## Call:
    ## lm(formula = formula, data = data)
    ## 
    ## Residuals:
    ##     Min      1Q  Median      3Q     Max 
    ## -7.5986 -3.1616 -0.8814  2.3546 20.8644 
    ## 
    ## Coefficients:
    ##                Estimate Std. Error t value Pr(>|t|)    
    ## (Intercept)    8.211725   0.684864  11.990  < 2e-16 ***
    ## gdp_thousands -0.043739   0.016267  -2.689  0.00812 ** 
    ## inflation      0.004781   0.019592   0.244  0.80762    
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
    ## 
    ## Residual standard error: 5.08 on 129 degrees of freedom
    ## Multiple R-squared:  0.05543,    Adjusted R-squared:  0.04079 
    ## F-statistic: 3.785 on 2 and 129 DF,  p-value: 0.02526

``` r
estimates <- coef(model)
```

## Bootstrap

**Non-parametric (case resampling).** Each replicate draws $n$ rows with
replacement and refits the model. Every country keeps its own (GDP,
unemployment, inflation) triple, so no distributional assumption is
made.

**Parametric.** Predictors are kept fixed and a new response is
simulated as $\hat y_i + \varepsilon_i^*$, with
$\varepsilon_i^* \sim N(0, \hat\sigma^2)$, where $\hat\sigma$ is the
residual standard error of the original fit.

In both cases the bias is $\bar\beta^* - \hat\beta$, the standard error
is the standard deviation of the $\beta^*$, and the 95% interval is the
2.5% to 97.5% percentile interval.

``` r
B <- 5000
boot_np <- bootstrap_nonparametric(formula, data, B = B)
boot_p  <- bootstrap_parametric(model, data, B = B)

summary_table <- rbind(
  cbind(method = "Non-parametric", summarise_bootstrap(boot_np, estimates)),
  cbind(method = "Parametric",     summarise_bootstrap(boot_p,  estimates))
)
```

| Method | Term | Estimate | Bias | Std. error | 95% CI |
|:---|:---|---:|---:|---:|:---|
| Non-parametric | Intercept (β₀) | 8.2117 | -0.1279 | 0.8401 | \[6.4829, 9.7556\] |
| Non-parametric | GDP per capita, k\$ (β₁) | -0.0437 | 0.0009 | 0.0132 | \[-0.0693, -0.0179\] |
| Non-parametric | Inflation (β₂) | 0.0048 | 0.0351 | 0.0650 | \[-0.0052, 0.2129\] |
| Parametric | Intercept (β₀) | 8.2117 | -0.0204 | 0.6834 | \[6.8768, 9.5073\] |
| Parametric | GDP per capita, k\$ (β₁) | -0.0437 | 0.0002 | 0.0163 | \[-0.0750, -0.0116\] |
| Parametric | Inflation (β₂) | 0.0048 | 0.0003 | 0.0195 | \[-0.0330, 0.0433\] |

<figure>
<img src="report_files/figure-gfm/plot-dist-1.png"
alt="Bootstrap distributions. Grey line: OLS estimate; dotted line: zero." />
<figcaption aria-hidden="true">Bootstrap distributions. Grey line: OLS
estimate; dotted line: zero.</figcaption>
</figure>

<figure>
<img src="report_files/figure-gfm/plot-ci-1.png"
alt="Bootstrap mean and 95% percentile interval of each coefficient." />
<figcaption aria-hidden="true">Bootstrap mean and 95% percentile
interval of each coefficient.</figcaption>
</figure>

## Results

- **GDP per capita (β₁).** The OLS estimate is -0.0437: each additional
  1000 international \$ of GDP per capita is associated with a lower
  expected unemployment rate, holding inflation constant. Both bootstrap
  intervals, non-parametric \[-0.0693, -0.0179\] and parametric
  \[-0.0750, -0.0116\], lie entirely below zero, so the negative effect
  holds up both when resampling countries and when simulating new
  responses under Gaussian errors.
- **Inflation (β₂).** The OLS estimate is 0.0048 and is not significant.
  Both bootstrap intervals, non-parametric \[-0.0052, 0.2129\] and
  parametric \[-0.0330, 0.0433\], contain zero. The non-parametric
  distribution is much wider and bimodal because of a single extreme
  observation, Zimbabwe (inflation of 255%). When a resample includes
  it, the estimate stays near zero. When it is left out (probability
  $(1 - 1/n)^n \approx e^{-1} \approx 37\%$), the slope is fitted only
  on moderate inflation rates and moves to the second mode around 0.1.
  The parametric bootstrap keeps every country in every sample, so it
  cannot show this sensitivity.
- **Fit.** The adjusted $R^2$ is 0.0408. GDP and inflation explain only
  a small share of the cross-country variation in unemployment, and
  other economic and social factors would be needed for a useful
  predictive model.

The bootstrap confirms the classical reading of the regression table:
GDP per capita has a robust but moderate negative association with
unemployment, and inflation has no detectable effect.

## Reproducibility

All random draws are seeded (`set.seed(123)`), and the exact package
versions are pinned in [`renv.lock`](../renv.lock). Run
`renv::restore()` from the project root to install them.
