#' Classification Tree with Adjusted p-values
#'
#' This function builds a classification tree based on raw or adjusted p-values using the results of a regression model.
#'
#' @param res An object of class `pima`, as returned by [pima()]. Other objects (lists of models, `pima.multi` objects, specification tables) are not supported.
#'   With more responses or tested coefficients, `response` and `coefficient`
#'   are predictors of the tree as the specification choices.
#' @param formula one-sided formula with the predictors of the tree, among
#'   `response`, `coefficient` and the specification choices (the columns
#'   `attr(spec_table(res), "spec_vars")`). The default `~ .` uses all of
#'   them; e.g. `~ . - family` drops one, `~ Z1 + Z2` keeps only the ones
#'   listed.
#' @param p.adjusted Logical. `TRUE` uses the adjusted p-values (`"p.adj"`)
#'   and `FALSE` the unadjusted ones (`"p"`); `NULL` (default) uses the
#'   adjusted ones when [pima()] applied a correction and the unadjusted ones
#'   otherwise. Same rules as [spec_curve()].
#' @param method used in [rpart::rpart()]: if `method="class"` it will classify significant p-values at level `alpha`
#' @param alpha used only when `method="class"`
#' @param control control options passed to [rpart::rpart.control()].
#' If `NULL`, `rpart.control(minsplit = 3)` is used.
#' @param p.sign.label labels of the two classes when `method = "class"`: a
#'   character vector with names `"ns"` (p-value above `alpha`) and `"sig"`
#'   (p-value at or below `alpha`), in any order, e.g.
#'   `c(ns = "not significant", sig = "significant")`. If `NULL` (default),
#'   `"> alpha"` and `"<= alpha"` (e.g. `"> 0.05"` and `"<= 0.05"`).
#' @param ... additional arguments passed to [rpart::rpart()].
#' @return Invisibly returns the fitted `rpart` object.
#'
#' @examples
#' # Example usage (assuming `res` is a pre-computed result object)
#' # pima_tree(res, p.adjusted = FALSE)
#' @family PIMA inference
#' @export
pima_tree <- function(
  res,
  formula = ~ .,
  p.adjusted = NULL,
  method = "class",
  alpha = 0.05,
  control = NULL,
  p.sign.label = NULL,
  ...
) {
  if (!inherits(res, "pima")) {
    stop("`res` must be a `pima` object, as returned by pima().", call. = FALSE)
  }
  if (is.null(control)) {
    control <- rpart::rpart.control(minsplit = 3)
  }
  if (!inherits(formula, "formula") || length(formula) != 2L) {
    stop("`formula` must be a one-sided formula, e.g. `~ .`.", call. = FALSE)
  }

  data <- spec_table(res)
  pv <- .pick_p(data, p.adjusted = p.adjusted)

  if (method == "class") {
    # both levels even when all the p-values are on the same side of alpha
    if(is.null(p.sign.label)){
      p.sign.label <- c(ns = sprintf("> %s", alpha), sig = sprintf("<= %s", alpha))
    }
    # labels matched by name, not by position
    if (length(p.sign.label) != 2L || !setequal(names(p.sign.label), c("ns", "sig"))) {
      stop("`p.sign.label` must be a vector with names \"ns\" and \"sig\", ",
           "e.g. c(ns = \"not significant\", sig = \"significant\").", call. = FALSE)
    }
    data[[pv]] <- factor(data[[pv]] <= alpha, levels = c(FALSE, TRUE),
                         labels = p.sign.label[c("ns", "sig")])
  }
  
  # no splitting yet: response and tested coefficient are predictors too
  vars <- c("response", "coefficient", attributes(data)$spec_vars)
  data <- data[, c(pv, vars), drop = FALSE]

  miss <- setdiff(all.vars(formula), c(".", vars))
  if (length(miss)) {
    stop(sprintf("`formula` variables are not available: %s (available: %s).",
                 paste(miss, collapse = ", "), paste(vars, collapse = ", ")),
         call. = FALSE)
  }

  pred <- attr(stats::terms(formula, data = data[vars]), "term.labels")
  tree_formula <- stats::reformulate(pred, response = pv)
  
  tree_model <- rpart::rpart(
    tree_formula,
    data = data,
    method = method,
    control = control,
    ...
  )

  rpart::printcp(tree_model)

  rpart.plot::rpart.plot(
    tree_model,
    type = 2,
    extra = "auto",
    fallen.leaves = TRUE,
    box.palette = "GnBu",
    shadow.col = "gray",
    tweak = 1.1,
    main = ""
  )
  invisible(tree_model)
}
