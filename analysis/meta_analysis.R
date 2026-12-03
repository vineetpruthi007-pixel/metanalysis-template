# -----------------------------------------------------------------------------
# Random-effects meta-analysis for every outcome in the extraction sheet.
#
# Usage (from the repository root):
#   Rscript analysis/meta_analysis.R                              # uses extraction/extraction_data.csv
#   Rscript analysis/meta_analysis.R analysis/example_data.csv    # try it on made-up demo data
#
# Requires: R >= 4.2, package `meta` >= 7.0   ->  install.packages("meta")
#
# For each outcome it writes to analysis/output/<outcome>/:
#   forest.pdf            forest plot with 95% prediction interval
#   funnel.pdf            funnel plot (only when >= 10 studies)
#   leave_one_out.pdf     influence analysis
#   subgroups.pdf         forest plot by `subgroup` (if the column is filled in)
#   summary.txt           pooled estimate, heterogeneity, Egger's test, sensitivity analyses
# -----------------------------------------------------------------------------

suppressPackageStartupMessages(library(meta))

# ---- Settings (match these to your protocol) --------------------------------
settings <- list(
  sm_binary     = "RR",    # "RR", "OR" or "RD"
  sm_continuous = "MD",    # "MD" or "SMD"
  method_tau    = "REML",  # between-study variance estimator
  hakn          = "HK",    # "HK" = Hartung-Knapp adjustment; "classic" = Wald-type CI
  min_funnel_k  = 10       # minimum studies for funnel plot / Egger's test
)

args     <- commandArgs(trailingOnly = TRUE)
in_file  <- if (length(args) >= 1) args[1] else "extraction/extraction_data.csv"
out_root <- "analysis/output"

if (!file.exists(in_file)) {
  stop("Cannot find ", in_file, ". Run this script from the repository root.")
}

dat <- read.csv(in_file, stringsAsFactors = FALSE, na.strings = c("", "NA"),
                strip.white = TRUE)

if (nrow(dat) == 0) {
  message("No rows in ", in_file, " yet - fill in the extraction sheet first.")
  quit(save = "no", status = 0)
}

dat$studlab <- paste0(dat$first_author, " ", dat$year)
dir.create(out_root, showWarnings = FALSE, recursive = TRUE)

# Fit one random-effects model for a set of rows of a single outcome type.
fit_model <- function(d, type) {
  common_args <- list(
    data = d, studlab = d$studlab,
    common = FALSE, random = TRUE,
    method.tau = settings$method_tau,
    method.random.ci = settings$hakn,
    prediction = TRUE
  )
  if (type == "binary") {
    do.call(metabin, c(list(
      event.e = d$events_int, n.e = d$n_int,
      event.c = d$events_ctrl, n.c = d$n_ctrl,
      sm = settings$sm_binary, method = "Inverse"
    ), common_args))
  } else if (type == "continuous") {
    do.call(metacont, c(list(
      n.e = d$n_int, mean.e = d$mean_int, sd.e = d$sd_int,
      n.c = d$n_ctrl, mean.c = d$mean_ctrl, sd.c = d$sd_ctrl,
      sm = settings$sm_continuous
    ), common_args))
  } else {
    stop("Unknown outcome_type '", type, "' (use 'binary' or 'continuous').")
  }
}

save_pdf <- function(path, expr, width = 10, height = 6) {
  pdf(path, width = width, height = height)
  on.exit(dev.off())
  force(expr)
}

for (oc in unique(dat$outcome)) {
  d    <- dat[dat$outcome == oc, , drop = FALSE]
  type <- unique(d$outcome_type)
  if (length(type) != 1) {
    warning("Outcome '", oc, "' has mixed outcome_type values - skipped.")
    next
  }

  safe_name <- gsub("[^A-Za-z0-9_-]+", "_", oc)
  out_dir   <- file.path(out_root, safe_name)
  dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

  k <- nrow(d)
  message("Outcome: ", oc, " (", type, ", k = ", k, ")")
  if (k < 2) {
    writeLines(paste0("Only ", k, " study - not pooled; report narratively."),
               file.path(out_dir, "summary.txt"))
    next
  }

  m <- fit_model(d, type)
  plot_height <- max(4, 2.5 + 0.35 * k)

  save_pdf(file.path(out_dir, "forest.pdf"),
           forest(m, sortvar = m$TE,print.tau2 = TRUE, print.I2 = TRUE),
           height = plot_height)

  inf <- metainf(m, pooled = "random")
  save_pdf(file.path(out_dir, "leave_one_out.pdf"), forest(inf), height = plot_height)

  egger <- NULL
  if (k >= settings$min_funnel_k) {
    save_pdf(file.path(out_dir, "funnel.pdf"), funnel(m), width = 7, height = 6)
    egger <- metabias(m, method.bias = "Egger", k.min = settings$min_funnel_k)
  }

  sub_m <- NULL
  if ("subgroup" %in% names(d) && any(!is.na(d$subgroup)) &&
      length(unique(na.omit(d$subgroup))) > 1) {
    sub_m <- update(m, subgroup = d$subgroup)
    save_pdf(file.path(out_dir, "subgroups.pdf"), forest(sub_m),
             height = plot_height + 2)
  }

  # Sensitivity: exclude studies at high risk of bias
  sens_rob <- NULL
  if ("rob_overall" %in% names(d)) {
    keep <- is.na(d$rob_overall) | !tolower(d$rob_overall) %in% c("high", "serious", "critical")
    if (sum(keep) >= 2 && sum(keep) < k) sens_rob <- fit_model(d[keep, , drop = FALSE], type)
  }

  sink(file.path(out_dir, "summary.txt"))
  cat("Outcome:", oc, "\nType:", type, "\nInput:", in_file, "\nRun:", format(Sys.time()), "\n\n")
  cat("==== Main analysis ====\n");                 print(summary(m))
  cat("\n==== Leave-one-out ====\n");               print(inf)
  if (!is.null(sens_rob)) { cat("\n==== Excluding high risk of bias ====\n"); print(summary(sens_rob)) }
  if (!is.null(sub_m))    { cat("\n==== Subgroup analysis ====\n");           print(sub_m) }
  if (!is.null(egger))    { cat("\n==== Egger's test ====\n");                print(egger) }
  else cat("\nFunnel plot / Egger's test not run (k <", settings$min_funnel_k, ").\n")
  sink()
}

message("Done. Results in ", normalizePath(out_root))
