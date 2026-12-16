# Bootstrap procedures for linear-regression coefficients ---------------------

#' Non-parametric (case-resampling) bootstrap.
#'
#' Resamples whole rows (countries) with replacement, so the joint relation
#' between response and predictors of each country is preserved, and refits
#' the model on every resample.
#'
#' @param formula Model formula.
#' @param data Data frame used to fit the model.
#' @param B Number of bootstrap replicates.
#' @return A `B x p` matrix of coefficients (one column per term).
bootstrap_nonparametric <- function(formula, data, B = 5000) {
  n <- nrow(data)
  coefs <- replicate(B, {
    idx <- sample(seq_len(n), size = n, replace = TRUE)
    coef(lm(formula, data = data[idx, ]))
  })
  t(coefs)
}

#' Parametric bootstrap under Gaussian errors.
#'
#' Keeps the predictors fixed and simulates new responses as
#' `fitted + N(0, sigma^2)`, where `sigma` is the residual standard error of
#' the original fit, then refits the model on every simulated sample.
#'
#' @param model A fitted `lm` object.
#' @param data The data frame the model was fitted on.
#' @param B Number of bootstrap replicates.
#' @return A `B x p` matrix of coefficients (one column per term).
bootstrap_parametric <- function(model, data, B = 5000) {
  formula <- formula(model)
  response <- all.vars(formula)[1]
  mu <- fitted(model)
  sigma <- summary(model)$sigma

  coefs <- replicate(B, {
    simulated <- data
    simulated[[response]] <- rnorm(nrow(data), mean = mu, sd = sigma)
    coef(lm(formula, data = simulated))
  })
  t(coefs)
}

#' Summarise a bootstrap distribution of coefficients.
#'
#' @param boot Matrix returned by one of the bootstrap functions.
#' @param estimate Named vector with the original coefficient estimates.
#' @param level Confidence level of the percentile interval.
#' @return A data frame with the estimate, bootstrap bias, standard error and
#'   percentile confidence interval of every term.
summarise_bootstrap <- function(boot, estimate, level = 0.95) {
  alpha <- (1 - level) / 2
  estimate <- estimate[colnames(boot)]

  data.frame(
    term = colnames(boot),
    estimate = unname(estimate),
    bias = unname(colMeans(boot) - estimate),
    std_error = unname(apply(boot, 2, sd)),
    ci_lower = unname(apply(boot, 2, quantile, probs = alpha)),
    ci_upper = unname(apply(boot, 2, quantile, probs = 1 - alpha)),
    row.names = NULL
  )
}

#' Convert a bootstrap matrix to long format (for plotting).
boot_to_long <- function(boot, method) {
  data.frame(
    method = method,
    term = rep(colnames(boot), each = nrow(boot)),
    value = as.vector(boot)
  )
}
