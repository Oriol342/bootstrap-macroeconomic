# Figures ----------------------------------------------------------------------

METHOD_COLOURS <- c("Non-parametric" = "#257de0", "Parametric" = "#f47230")

TERM_LABELS <- c(
  "(Intercept)" = "Intercept (β₀)",
  "gdp_thousands" = "GDP per capita, k$ (β₁)",
  "inflation" = "Inflation (β₂)"
)

theme_report <- function() {
  ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(
      text = ggplot2::element_text(colour = "#191919"),
      axis.text = ggplot2::element_text(colour = "#666666"),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_line(colour = "#ececec", linewidth = 0.3),
      strip.text = ggplot2::element_text(face = "bold", hjust = 0),
      legend.position = "top",
      legend.justification = "left",
      plot.title.position = "plot"
    )
}

label_terms <- function(term) {
  factor(TERM_LABELS[term], levels = TERM_LABELS)
}

#' Scatter plots of unemployment against each predictor.
plot_data <- function(data) {
  long <- rbind(
    data.frame(
      predictor = "GDP per capita, PPP (thousand int. $)",
      x = data$gdp_thousands, unemployment = data$unemployment
    ),
    data.frame(
      predictor = "Inflation, consumer prices (annual %)",
      x = data$inflation, unemployment = data$unemployment
    )
  )

  ggplot2::ggplot(long, ggplot2::aes(x, unemployment)) +
    ggplot2::geom_point(colour = "#257de0", alpha = 0.7, size = 2) +
    ggplot2::geom_smooth(
      method = "lm", formula = y ~ x, se = FALSE,
      colour = "#191919", linewidth = 0.6
    ) +
    ggplot2::facet_wrap(~predictor, scales = "free_x") +
    ggplot2::labs(x = NULL, y = "Unemployment (% of labour force)") +
    theme_report()
}

#' Bootstrap distributions of every coefficient, one panel per term.
#'
#' The solid grey line marks the OLS estimate, the dotted line marks zero.
plot_bootstrap_distributions <- function(boot_long, estimates) {
  boot_long$term <- label_terms(boot_long$term)
  ref <- data.frame(term = label_terms(names(estimates)), estimate = unname(estimates))

  ggplot2::ggplot(boot_long, ggplot2::aes(value, colour = method)) +
    ggplot2::geom_vline(xintercept = 0, linetype = "dotted", colour = "#666666") +
    ggplot2::geom_vline(data = ref, ggplot2::aes(xintercept = estimate), colour = "#999999") +
    ggplot2::geom_density(linewidth = 0.8) +
    ggplot2::facet_wrap(~term, scales = "free") +
    ggplot2::scale_colour_manual(values = METHOD_COLOURS, name = NULL) +
    ggplot2::labs(x = "Bootstrap coefficient estimate", y = "Density") +
    theme_report()
}

#' Percentile confidence intervals of both bootstrap methods, per term.
plot_confidence_intervals <- function(summary_table) {
  summary_table$term <- label_terms(summary_table$term)

  ggplot2::ggplot(
    summary_table,
    ggplot2::aes(y = method, x = estimate + bias, xmin = ci_lower, xmax = ci_upper, colour = method)
  ) +
    ggplot2::geom_vline(xintercept = 0, linetype = "dotted", colour = "#666666") +
    ggplot2::geom_errorbar(width = 0.2, linewidth = 0.8, orientation = "y") +
    ggplot2::geom_point(size = 2.5) +
    ggplot2::facet_wrap(~term, scales = "free_x", ncol = 1) +
    ggplot2::scale_colour_manual(values = METHOD_COLOURS, guide = "none") +
    ggplot2::labs(x = "Coefficient (bootstrap mean and 95% percentile CI)", y = NULL) +
    theme_report()
}
