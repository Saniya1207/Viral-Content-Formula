# =============================================================================
# The Viral Content Formula — Stage 3: Exploratory & Statistical Analysis
# Script:  R/03_analysis.R
# Author:  Saniya (Data Analyst)
# Stack:   R only (tidyverse + base R stats — zero extra packages)
# Inputs:  data/vk_posts_cleaned_english.csv (23,453 rows x 20 cols, 0 Cyrillic)
# Outputs: findings/tables/*.csv (14 aggregated summary & test tables)
#
# Usage (from project root directory):
#   Rscript R/03_analysis.R
#
# Methodological reminders:
#   - Engagement is heavily right-skewed -> report median & IQR, not just mean.
#   - Follower counts are missing -> compare RAW and AUTHOR-NORMALIZED results.
#   - Large N makes tiny differences "statistically significant" -> always report
#     effect sizes alongside p-values.
#   - Every post already has >= 501 likes (popular-posts selection bias).
#   - Timestamps have an UNVERIFIED original timezone (UTC used only to parse).
#   - Observational metadata only: association != causation.
# =============================================================================

suppressPackageStartupMessages(library(tidyverse))

# Create output directory automatically if missing
out_dir <- "findings/tables"
if (!dir.exists(out_dir)) {
  dir.create(out_dir, recursive = TRUE)
}

cat("=============================================================================\n")
cat("THE VIRAL CONTENT FORMULA — STAGE 3 ANALYSIS (R/03_analysis.R)\n")
cat("=============================================================================\n\n")

# =============================================================================
# SECTION 1: LOAD DATA & AUTHOR-NORMALIZATION
# =============================================================================
cat("--- SECTION 1: Load Data & Author-Normalization ---\n")

vk_raw <- read_csv(
  "data/vk_posts_cleaned_english.csv",
  locale = locale(encoding = "UTF-8"),
  show_col_types = FALSE
)

cat(sprintf("Loaded data/vk_posts_cleaned_english.csv: %d rows x %d columns\n",
            nrow(vk_raw), ncol(vk_raw)))

# Verify exact weekday and time_of_day labels before casting to ordered factors
tod_levels <- c("Morning", "Afternoon", "Evening", "Night")
weekday_levels <- c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")

unexpected_tod <- setdiff(unique(vk_raw$time_of_day), tod_levels)
unexpected_wd  <- setdiff(unique(vk_raw$weekday), weekday_levels)
if (length(unexpected_tod) > 0) {
  stop("Unexpected time_of_day labels: ", paste(unexpected_tod, collapse = ", "))
}
if (length(unexpected_wd) > 0) {
  stop("Unexpected weekday labels: ", paste(unexpected_wd, collapse = ", "))
}

# Build clean analysis dataframe with explicit factor levels
vk <- vk_raw %>%
  mutate(
    time_of_day  = factor(time_of_day, levels = tod_levels),
    weekday      = factor(weekday, levels = weekday_levels),
    content_type = factor(content_type),
    has_hashtag  = as.logical(has_hashtag),
    top25        = as.logical(top25)
  )

# Double-check no NAs were introduced by factor casting
stopifnot(sum(is.na(vk$time_of_day)) == 0)
stopifnot(sum(is.na(vk$weekday)) == 0)
stopifnot(sum(is.na(vk$engagement)) == 0)

# Per-author summary (used to normalize for missing follower counts)
author_summary <- vk %>%
  group_by(author_id) %>%
  summarise(
    author_n_posts        = n(),
    author_median_eng     = median(engagement),
    author_iqr_eng        = IQR(engagement),
    author_q1_eng         = quantile(engagement, 0.25),
    author_q3_eng         = quantile(engagement, 0.75),
    author_min_eng        = min(engagement),
    author_max_eng        = max(engagement),
    author_top25_rate_pct = round(mean(top25) * 100, 2),
    .groups = "drop"
  ) %>%
  arrange(desc(author_median_eng))

# Ensure no division by zero when normalizing
stopifnot(all(author_summary$author_median_eng > 0))

write_csv(author_summary, file.path(out_dir, "author_summary.csv"))
cat(sprintf("Unique authors: %d (posts per author range: %d to %d)\n",
            nrow(author_summary),
            min(author_summary$author_n_posts),
            max(author_summary$author_n_posts)))

# Add author-normalized engagement features
#   eng_ratio_author = 1.0 means the post hit exactly its own author's median.
#   eng_ratio_author = 2.0 means the post got 2x its own author's median.
vk <- vk %>%
  left_join(
    author_summary %>% select(author_id, author_n_posts, author_median_eng),
    by = "author_id"
  ) %>%
  mutate(
    eng_ratio_author     = engagement / author_median_eng,
    eng_above_author_med = engagement > author_median_eng
  )

# Overall distribution summary table (printed to console)
dist_row <- function(x, label) {
  x_clean <- x[!is.na(x)]
  tibble(
    variable = label,
    n_valid  = length(x_clean),
    n_na     = sum(is.na(x)),
    min      = min(x_clean),
    q1       = as.numeric(quantile(x_clean, 0.25)),
    median   = median(x_clean),
    q3       = as.numeric(quantile(x_clean, 0.75)),
    max      = max(x_clean),
    iqr      = IQR(x_clean)
  )
}

overall_dist <- bind_rows(
  dist_row(vk$engagement, "engagement"),
  dist_row(vk$likes, "likes"),
  dist_row(vk$comments, "comments"),
  dist_row(vk$reposts, "reposts"),
  dist_row(vk$text_length, "text_length"),
  dist_row(author_summary$author_n_posts, "author_n_posts"),
  dist_row(author_summary$author_median_eng, "author_median_eng")
)

cat("\nOverall Distributions (min, Q1, median, Q3, max, IQR):\n")
print(overall_dist, width = Inf)
cat("\n")


# =============================================================================
# SECTION 2: HELPER FUNCTIONS FOR EFFECT SIZES & TIDY POST-HOC TESTS
# =============================================================================
# Simple, clearly documented helpers so anyone can verify the math in viva.

# 2a. Kruskal-Wallis effect sizes
#   epsilon_squared = H / (n - 1)          (conservative, commonly taught)
#   eta_squared_H   = (H - k + 1) / (n - k) (adjusted for number of groups k)
kw_effect_size <- function(kw_test, n, k) {
  H <- unname(kw_test$statistic)
  eps_sq <- H / (n - 1)
  eta_sq <- (H - k + 1) / (n - k)
  list(epsilon_squared = eps_sq, eta_squared_H = eta_sq)
}

# 2b. Wilcoxon rank-sum exact large-sample Z (with tie correction) and r = |Z| / sqrt(n)
#   Why compute Z directly from the ranks instead of qnorm(p/2)?
#   For very large N (23,453), R's wilcox.test() can underflow p to exact 0,
#   which would falsely cap |Z| at ~37.54. Computing Z from the tie-corrected
#   Mann-Whitney variance formula gives the TRUE Z and r with zero underflow.
#   Sign convention: positive if level 2 has higher mean rank than level 1.
wilcox_r <- function(x, g) {
  g <- as.factor(g)
  stopifnot(nlevels(g) == 2)
  lvls <- levels(g)
  w <- wilcox.test(x ~ g, exact = FALSE, correct = TRUE)

  # Ranks and group sizes
  ranks <- rank(x)
  n1 <- sum(g == lvls[1])
  n2 <- sum(g == lvls[2])
  n  <- n1 + n2

  # Mann-Whitney U for level 2 (positive if level 2 ranks higher than level 1)
  r2_sum <- sum(ranks[g == lvls[2]])
  u2 <- r2_sum - n2 * (n2 + 1) / 2
  mu_u <- n1 * n2 / 2

  # Tie correction factor for variance
  tie_counts <- table(ranks)
  tie_corr <- sum(tie_counts^3 - tie_counts) / (n * (n - 1))
  sigma_u <- sqrt((n1 * n2 / 12) * (n + 1 - tie_corr))

  # Continuity-corrected Z (matches wilcox.test(..., correct = TRUE))
  diff_u <- u2 - mu_u
  cc <- ifelse(diff_u == 0, 0, sign(diff_u) * 0.5)
  z_val <- (diff_u - cc) / sigma_u
  r_val <- abs(z_val) / sqrt(n)

  # Compute exact two-sided p-value (use log scale check to avoid underflow flag)
  p_exact <- if (w$p.value > 0) w$p.value else 2 * pnorm(-abs(z_val))

  list(
    W = unname(w$statistic),
    p_value = p_exact,
    Z = z_val,
    r = r_val,
    direction = paste0(lvls[2], ifelse(diff_u >= 0, " >= ", " < "), lvls[1])
  )
}

# 2c. Cramer's V for Chi-square test of independence
#   V = sqrt( X^2 / (n * (min(nrow, ncol) - 1)) )
cramers_v <- function(chi_test, tbl) {
  chi_sq <- unname(chi_test$statistic)
  n <- sum(tbl)
  k_min <- min(nrow(tbl), ncol(tbl)) - 1
  sqrt(chi_sq / (n * k_min))
}

# 2d. Tidy pairwise Wilcoxon rank-sum test with Benjamini-Hochberg (BH) adjustment
pairwise_wilcox_tidy <- function(x, g) {
  pw <- pairwise.wilcox.test(x, g, p.adjust.method = "BH", exact = FALSE)
  mat <- pw$p.value
  out <- expand.grid(
    group2 = rownames(mat),
    group1 = colnames(mat),
    stringsAsFactors = FALSE
  ) %>%
    as_tibble() %>%
    mutate(p_adj = as.vector(mat)) %>%
    filter(!is.na(p_adj)) %>%
    select(group1, group2, p_adj) %>%
    mutate(significant_05 = p_adj < 0.05) %>%
    arrange(p_adj)
  out
}

# 2e. Magnitude label helpers (standard beginner-friendly thresholds)
label_r <- function(val) {
  v <- abs(val)
  case_when(
    v < 0.10 ~ "negligible",
    v < 0.30 ~ "small",
    v < 0.50 ~ "medium",
    TRUE     ~ "large"
  )
}

label_eps2 <- function(val) {
  case_when(
    val < 0.01 ~ "negligible",
    val < 0.06 ~ "small",
    val < 0.14 ~ "medium",
    TRUE       ~ "large"
  )
}

label_cramers_v <- function(val, tbl) {
  df_star <- min(nrow(tbl), ncol(tbl)) - 1
  if (df_star == 1) {
    case_when(val < 0.10 ~ "negligible", val < 0.30 ~ "small", val < 0.50 ~ "medium", TRUE ~ "large")
  } else if (df_star == 2) {
    case_when(val < 0.07 ~ "negligible", val < 0.21 ~ "small", val < 0.35 ~ "medium", TRUE ~ "large")
  } else if (df_star == 3) {
    case_when(val < 0.06 ~ "negligible", val < 0.17 ~ "small", val < 0.29 ~ "medium", TRUE ~ "large")
  } else {
    case_when(val < 0.05 ~ "negligible", val < 0.15 ~ "small", val < 0.25 ~ "medium", TRUE ~ "large")
  }
}

# Helper to build a single row for the consolidated tests_summary table
test_row <- function(rq, test, variable, metric, statistic, df, p_value,
                     effect_metric, effect_value, effect_magnitude) {
  tibble(
    rq               = rq,
    test             = test,
    variable         = variable,
    metric           = metric,
    statistic        = round(as.numeric(statistic), 4),
    df               = as.character(df),
    p_value          = signif(as.numeric(p_value), 4),
    effect_metric    = effect_metric,
    effect_value     = round(as.numeric(effect_value), 4),
    effect_magnitude = effect_magnitude
  )
}

# Collect all hypothesis tests here
tests_list <- list()


# =============================================================================
# SECTION 3: RQ1 — CONTENT TYPE VS ENGAGEMENT
# =============================================================================
cat("--- SECTION 3: RQ1 — Content Type vs Engagement ---\n")

rq1_summary <- vk %>%
  group_by(content_type) %>%
  summarise(
    n                    = n(),
    pct                  = round(n() / nrow(vk) * 100, 2),
    median_eng           = median(engagement),
    iqr_eng              = IQR(engagement),
    q1_eng               = as.numeric(quantile(engagement, 0.25)),
    q3_eng               = as.numeric(quantile(engagement, 0.75)),
    median_likes         = median(likes),
    median_comments      = median(comments),
    median_reposts       = median(reposts),
    top25_rate_pct       = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author    = round(IQR(eng_ratio_author), 3),
    small_group          = n() < 100,
    .groups = "drop"
  ) %>%
  arrange(desc(median_eng))

write_csv(rq1_summary, file.path(out_dir, "rq1_content_type_summary.csv"))
print(rq1_summary, width = Inf)

# Kruskal-Wallis: raw engagement
kw_rq1_raw <- kruskal.test(engagement ~ content_type, data = vk)
eff_rq1_raw <- kw_effect_size(kw_rq1_raw, nrow(vk), nlevels(vk$content_type))
cat(sprintf("RQ1 KW (raw):    H = %.2f, df = %d, p = %.3e, eps2 = %.4f (%s), eta2_H = %.4f\n",
            kw_rq1_raw$statistic, kw_rq1_raw$parameter, kw_rq1_raw$p.value,
            eff_rq1_raw$epsilon_squared, label_eps2(eff_rq1_raw$epsilon_squared),
            eff_rq1_raw$eta_squared_H))

# Kruskal-Wallis: author-normalized engagement
kw_rq1_auth <- kruskal.test(eng_ratio_author ~ content_type, data = vk)
eff_rq1_auth <- kw_effect_size(kw_rq1_auth, nrow(vk), nlevels(vk$content_type))
cat(sprintf("RQ1 KW (author): H = %.2f, df = %d, p = %.3e, eps2 = %.4f (%s), eta2_H = %.4f\n",
            kw_rq1_auth$statistic, kw_rq1_auth$parameter, kw_rq1_auth$p.value,
            eff_rq1_auth$epsilon_squared, label_eps2(eff_rq1_auth$epsilon_squared),
            eff_rq1_auth$eta_squared_H))

# Pairwise Wilcoxon (BH)
pw_rq1_raw  <- pairwise_wilcox_tidy(vk$engagement, vk$content_type)
pw_rq1_auth <- pairwise_wilcox_tidy(vk$eng_ratio_author, vk$content_type)
write_csv(pw_rq1_raw, file.path(out_dir, "rq1_pairwise_raw.csv"))
write_csv(pw_rq1_auth, file.path(out_dir, "rq1_pairwise_author.csv"))

tests_list[["rq1_raw"]] <- test_row(
  "RQ1", "Kruskal-Wallis", "content_type", "engagement (raw)",
  kw_rq1_raw$statistic, kw_rq1_raw$parameter, kw_rq1_raw$p.value,
  "epsilon_squared", eff_rq1_raw$epsilon_squared, label_eps2(eff_rq1_raw$epsilon_squared)
)
tests_list[["rq1_auth"]] <- test_row(
  "RQ1", "Kruskal-Wallis", "content_type", "eng_ratio_author",
  kw_rq1_auth$statistic, kw_rq1_auth$parameter, kw_rq1_auth$p.value,
  "epsilon_squared", eff_rq1_auth$epsilon_squared, label_eps2(eff_rq1_auth$epsilon_squared)
)
cat("\n")


# =============================================================================
# SECTION 4: RQ2 — HASHTAGS VS ENGAGEMENT
# =============================================================================
cat("--- SECTION 4: RQ2 — Hashtags vs Engagement ---\n")

rq2_has_summary <- vk %>%
  group_by(has_hashtag) %>%
  summarise(
    n                       = n(),
    pct                     = round(n() / nrow(vk) * 100, 2),
    median_eng              = median(engagement),
    iqr_eng                 = IQR(engagement),
    q1_eng                  = as.numeric(quantile(engagement, 0.25)),
    q3_eng                  = as.numeric(quantile(engagement, 0.75)),
    top25_rate_pct          = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author    = round(IQR(eng_ratio_author), 3),
    .groups = "drop"
  )

write_csv(rq2_has_summary, file.path(out_dir, "rq2_has_hashtag_summary.csv"))
print(rq2_has_summary, width = Inf)

# Wilcoxon rank-sum tests (raw & author-normalized)
wx_rq2_raw  <- wilcox_r(vk$engagement, vk$has_hashtag)
wx_rq2_auth <- wilcox_r(vk$eng_ratio_author, vk$has_hashtag)

cat(sprintf("RQ2 Wilcoxon (raw):    W = %.0f, Z = %.2f, p = %.3e, r = %.4f (%s) [%s]\n",
            wx_rq2_raw$W, wx_rq2_raw$Z, wx_rq2_raw$p_value,
            wx_rq2_raw$r, label_r(wx_rq2_raw$r), wx_rq2_raw$direction))
cat(sprintf("RQ2 Wilcoxon (author): W = %.0f, Z = %.2f, p = %.3e, r = %.4f (%s) [%s]\n",
            wx_rq2_auth$W, wx_rq2_auth$Z, wx_rq2_auth$p_value,
            wx_rq2_auth$r, label_r(wx_rq2_auth$r), wx_rq2_auth$direction))

# Exact hashtag_count summary (0, 1, 2, 3, 4) + grouped bucket ("0", "1", "2+")
rq2_exact <- vk %>%
  group_by(group_value = as.character(hashtag_count)) %>%
  summarise(
    n                       = n(),
    pct                     = round(n() / nrow(vk) * 100, 2),
    median_eng              = median(engagement),
    iqr_eng                 = IQR(engagement),
    q1_eng                  = as.numeric(quantile(engagement, 0.25)),
    q3_eng                  = as.numeric(quantile(engagement, 0.75)),
    top25_rate_pct          = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author    = round(IQR(eng_ratio_author), 3),
    small_group_lt30        = n() < 30,
    .groups = "drop"
  ) %>%
  mutate(grouping = "exact_count") %>%
  select(grouping, everything())

rq2_bucket <- vk %>%
  mutate(
    hashtag_bucket = case_when(
      hashtag_count == 0 ~ "0",
      hashtag_count == 1 ~ "1",
      TRUE               ~ "2+"
    ),
    hashtag_bucket = factor(hashtag_bucket, levels = c("0", "1", "2+"))
  ) %>%
  group_by(group_value = as.character(hashtag_bucket)) %>%
  summarise(
    n                       = n(),
    pct                     = round(n() / nrow(vk) * 100, 2),
    median_eng              = median(engagement),
    iqr_eng                 = IQR(engagement),
    q1_eng                  = as.numeric(quantile(engagement, 0.25)),
    q3_eng                  = as.numeric(quantile(engagement, 0.75)),
    top25_rate_pct          = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author    = round(IQR(eng_ratio_author), 3),
    small_group_lt30        = n() < 30,
    .groups = "drop"
  ) %>%
  mutate(grouping = "bucket_0_1_2plus") %>%
  select(grouping, everything())

rq2_count_summary <- bind_rows(rq2_exact, rq2_bucket)
write_csv(rq2_count_summary, file.path(out_dir, "rq2_hashtag_count_summary.csv"))
cat("\nHashtag Count Summary (exact & bucketed):\n")
print(rq2_count_summary, width = Inf)

# Spearman rank correlation (hashtag_count vs engagement & eng_ratio_author)
sp_rq2_raw  <- cor.test(vk$hashtag_count, vk$engagement, method = "spearman", exact = FALSE)
sp_rq2_auth <- cor.test(vk$hashtag_count, vk$eng_ratio_author, method = "spearman", exact = FALSE)

cat(sprintf("RQ2 Spearman (raw):    rho = %.4f, p = %.3e (%s)\n",
            sp_rq2_raw$estimate, sp_rq2_raw$p.value, label_r(sp_rq2_raw$estimate)))
cat(sprintf("RQ2 Spearman (author): rho = %.4f, p = %.3e (%s)\n",
            sp_rq2_auth$estimate, sp_rq2_auth$p.value, label_r(sp_rq2_auth$estimate)))

tests_list[["rq2_wx_raw"]] <- test_row(
  "RQ2", "Wilcoxon rank-sum", "has_hashtag", "engagement (raw)",
  wx_rq2_raw$W, NA, wx_rq2_raw$p_value,
  "r (|Z|/sqrt(n))", wx_rq2_raw$r, label_r(wx_rq2_raw$r)
)
tests_list[["rq2_wx_auth"]] <- test_row(
  "RQ2", "Wilcoxon rank-sum", "has_hashtag", "eng_ratio_author",
  wx_rq2_auth$W, NA, wx_rq2_auth$p_value,
  "r (|Z|/sqrt(n))", wx_rq2_auth$r, label_r(wx_rq2_auth$r)
)
tests_list[["rq2_sp_raw"]] <- test_row(
  "RQ2", "Spearman correlation", "hashtag_count", "engagement (raw)",
  sp_rq2_raw$estimate, NA, sp_rq2_raw$p.value,
  "Spearman rho", sp_rq2_raw$estimate, label_r(sp_rq2_raw$estimate)
)
tests_list[["rq2_sp_auth"]] <- test_row(
  "RQ2", "Spearman correlation", "hashtag_count", "eng_ratio_author",
  sp_rq2_auth$estimate, NA, sp_rq2_auth$p.value,
  "Spearman rho", sp_rq2_auth$estimate, label_r(sp_rq2_auth$estimate)
)
cat("\n")


# =============================================================================
# SECTION 5: RQ3 — POSTING TIME (TIME OF DAY, WEEKDAY, HOUR)
# =============================================================================
cat("--- SECTION 5: RQ3 — Posting Time (NOTE: original timezone is UNVERIFIED) ---\n")

# 5a. Time of Day
rq3_tod_summary <- vk %>%
  group_by(time_of_day) %>%
  summarise(
    n                       = n(),
    pct                     = round(n() / nrow(vk) * 100, 2),
    median_eng              = median(engagement),
    iqr_eng                 = IQR(engagement),
    q1_eng                  = as.numeric(quantile(engagement, 0.25)),
    q3_eng                  = as.numeric(quantile(engagement, 0.75)),
    top25_rate_pct          = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author    = round(IQR(eng_ratio_author), 3),
    .groups = "drop"
  )

write_csv(rq3_tod_summary, file.path(out_dir, "rq3_time_of_day_summary.csv"))
cat("\nTime of Day Summary:\n")
print(rq3_tod_summary, width = Inf)

kw_rq3_tod_raw  <- kruskal.test(engagement ~ time_of_day, data = vk)
eff_rq3_tod_raw <- kw_effect_size(kw_rq3_tod_raw, nrow(vk), nlevels(vk$time_of_day))
kw_rq3_tod_auth <- kruskal.test(eng_ratio_author ~ time_of_day, data = vk)
eff_rq3_tod_auth <- kw_effect_size(kw_rq3_tod_auth, nrow(vk), nlevels(vk$time_of_day))

cat(sprintf("RQ3 Time of Day KW (raw):    H = %.2f, df = %d, p = %.3e, eps2 = %.4f (%s)\n",
            kw_rq3_tod_raw$statistic, kw_rq3_tod_raw$parameter, kw_rq3_tod_raw$p.value,
            eff_rq3_tod_raw$epsilon_squared, label_eps2(eff_rq3_tod_raw$epsilon_squared)))
cat(sprintf("RQ3 Time of Day KW (author): H = %.2f, df = %d, p = %.3e, eps2 = %.4f (%s)\n",
            kw_rq3_tod_auth$statistic, kw_rq3_tod_auth$parameter, kw_rq3_tod_auth$p.value,
            eff_rq3_tod_auth$epsilon_squared, label_eps2(eff_rq3_tod_auth$epsilon_squared)))

write_csv(pairwise_wilcox_tidy(vk$engagement, vk$time_of_day),
          file.path(out_dir, "rq3_tod_pairwise_raw.csv"))
write_csv(pairwise_wilcox_tidy(vk$eng_ratio_author, vk$time_of_day),
          file.path(out_dir, "rq3_tod_pairwise_author.csv"))

tests_list[["rq3_tod_raw"]] <- test_row(
  "RQ3", "Kruskal-Wallis", "time_of_day", "engagement (raw)",
  kw_rq3_tod_raw$statistic, kw_rq3_tod_raw$parameter, kw_rq3_tod_raw$p.value,
  "epsilon_squared", eff_rq3_tod_raw$epsilon_squared, label_eps2(eff_rq3_tod_raw$epsilon_squared)
)
tests_list[["rq3_tod_auth"]] <- test_row(
  "RQ3", "Kruskal-Wallis", "time_of_day", "eng_ratio_author",
  kw_rq3_tod_auth$statistic, kw_rq3_tod_auth$parameter, kw_rq3_tod_auth$p.value,
  "epsilon_squared", eff_rq3_tod_auth$epsilon_squared, label_eps2(eff_rq3_tod_auth$epsilon_squared)
)

# 5b. Weekday
rq3_wd_summary <- vk %>%
  group_by(weekday) %>%
  summarise(
    n                       = n(),
    pct                     = round(n() / nrow(vk) * 100, 2),
    median_eng              = median(engagement),
    iqr_eng                 = IQR(engagement),
    q1_eng                  = as.numeric(quantile(engagement, 0.25)),
    q3_eng                  = as.numeric(quantile(engagement, 0.75)),
    top25_rate_pct          = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author    = round(IQR(eng_ratio_author), 3),
    .groups = "drop"
  )

write_csv(rq3_wd_summary, file.path(out_dir, "rq3_weekday_summary.csv"))
cat("\nWeekday Summary:\n")
print(rq3_wd_summary, width = Inf)

kw_rq3_wd_raw  <- kruskal.test(engagement ~ weekday, data = vk)
eff_rq3_wd_raw <- kw_effect_size(kw_rq3_wd_raw, nrow(vk), nlevels(vk$weekday))
kw_rq3_wd_auth <- kruskal.test(eng_ratio_author ~ weekday, data = vk)
eff_rq3_wd_auth <- kw_effect_size(kw_rq3_wd_auth, nrow(vk), nlevels(vk$weekday))

cat(sprintf("RQ3 Weekday KW (raw):    H = %.2f, df = %d, p = %.3e, eps2 = %.4f (%s)\n",
            kw_rq3_wd_raw$statistic, kw_rq3_wd_raw$parameter, kw_rq3_wd_raw$p.value,
            eff_rq3_wd_raw$epsilon_squared, label_eps2(eff_rq3_wd_raw$epsilon_squared)))
cat(sprintf("RQ3 Weekday KW (author): H = %.2f, df = %d, p = %.3e, eps2 = %.4f (%s)\n",
            kw_rq3_wd_auth$statistic, kw_rq3_wd_auth$parameter, kw_rq3_wd_auth$p.value,
            eff_rq3_wd_auth$epsilon_squared, label_eps2(eff_rq3_wd_auth$epsilon_squared)))

write_csv(pairwise_wilcox_tidy(vk$engagement, vk$weekday),
          file.path(out_dir, "rq3_weekday_pairwise_raw.csv"))
write_csv(pairwise_wilcox_tidy(vk$eng_ratio_author, vk$weekday),
          file.path(out_dir, "rq3_weekday_pairwise_author.csv"))

tests_list[["rq3_wd_raw"]] <- test_row(
  "RQ3", "Kruskal-Wallis", "weekday", "engagement (raw)",
  kw_rq3_wd_raw$statistic, kw_rq3_wd_raw$parameter, kw_rq3_wd_raw$p.value,
  "epsilon_squared", eff_rq3_wd_raw$epsilon_squared, label_eps2(eff_rq3_wd_raw$epsilon_squared)
)
tests_list[["rq3_wd_auth"]] <- test_row(
  "RQ3", "Kruskal-Wallis", "weekday", "eng_ratio_author",
  kw_rq3_wd_auth$statistic, kw_rq3_wd_auth$parameter, kw_rq3_wd_auth$p.value,
  "epsilon_squared", eff_rq3_wd_auth$epsilon_squared, label_eps2(eff_rq3_wd_auth$epsilon_squared)
)

# 5c. Hourly summary (0-23, for Stage 4 charts)
rq3_hourly_summary <- vk %>%
  group_by(hour) %>%
  summarise(
    n                       = n(),
    pct                     = round(n() / nrow(vk) * 100, 2),
    median_eng              = median(engagement),
    iqr_eng                 = IQR(engagement),
    top25_rate_pct          = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author    = round(IQR(eng_ratio_author), 3),
    .groups = "drop"
  ) %>%
  arrange(hour)

write_csv(rq3_hourly_summary, file.path(out_dir, "rq3_hourly_summary.csv"))
cat(sprintf("\nSaved hourly summary (hours %d-%d). Top hour (raw): %02d:00 (median %.0f); Top hour (author): %02d:00 (median ratio %.3f)\n\n",
            min(rq3_hourly_summary$hour), max(rq3_hourly_summary$hour),
            rq3_hourly_summary$hour[which.max(rq3_hourly_summary$median_eng)],
            max(rq3_hourly_summary$median_eng),
            rq3_hourly_summary$hour[which.max(rq3_hourly_summary$median_eng_ratio_author)],
            max(rq3_hourly_summary$median_eng_ratio_author)))


# =============================================================================
# SECTION 6: RQ4 — CONTENT TYPE x TIME OF DAY COMBINATIONS
# =============================================================================
cat("--- SECTION 6: RQ4 — Content Type x Time of Day Combinations ---\n")

rq4_combo_summary <- vk %>%
  group_by(content_type, time_of_day) %>%
  summarise(
    n                       = n(),
    pct                     = round(n() / nrow(vk) * 100, 2),
    median_eng              = median(engagement),
    iqr_eng                 = IQR(engagement),
    top25_rate_pct          = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author    = round(IQR(eng_ratio_author), 3),
    reliable_group          = n() >= 100,
    .groups = "drop"
  ) %>%
  arrange(desc(reliable_group), desc(median_eng))

write_csv(rq4_combo_summary, file.path(out_dir, "rq4_combo_summary.csv"))

cat("Reliable combos (n >= 100) — Top 10 by RAW median engagement:\n")
print(rq4_combo_summary %>% filter(reliable_group) %>% head(10), width = Inf)
cat("\nUnreliable small combos (n < 100 — NOT treated as winners):\n")
print(rq4_combo_summary %>% filter(!reliable_group), width = Inf)

# Kruskal-Wallis across reliable combinations (n >= 100)
reliable_keys <- rq4_combo_summary %>%
  filter(reliable_group) %>%
  select(content_type, time_of_day)

vk_rq4 <- vk %>%
  inner_join(reliable_keys, by = c("content_type", "time_of_day")) %>%
  mutate(combo = factor(paste(content_type, time_of_day, sep = " | ")))

kw_rq4_raw  <- kruskal.test(engagement ~ combo, data = vk_rq4)
eff_rq4_raw <- kw_effect_size(kw_rq4_raw, nrow(vk_rq4), nlevels(vk_rq4$combo))
kw_rq4_auth <- kruskal.test(eng_ratio_author ~ combo, data = vk_rq4)
eff_rq4_auth <- kw_effect_size(kw_rq4_auth, nrow(vk_rq4), nlevels(vk_rq4$combo))

cat(sprintf("\nRQ4 Reliable Combos (k=%d, n=%d) KW (raw):    H = %.2f, df = %d, p = %.3e, eps2 = %.4f (%s)\n",
            nlevels(vk_rq4$combo), nrow(vk_rq4),
            kw_rq4_raw$statistic, kw_rq4_raw$parameter, kw_rq4_raw$p.value,
            eff_rq4_raw$epsilon_squared, label_eps2(eff_rq4_raw$epsilon_squared)))
cat(sprintf("RQ4 Reliable Combos (k=%d, n=%d) KW (author): H = %.2f, df = %d, p = %.3e, eps2 = %.4f (%s)\n\n",
            nlevels(vk_rq4$combo), nrow(vk_rq4),
            kw_rq4_auth$statistic, kw_rq4_auth$parameter, kw_rq4_auth$p.value,
            eff_rq4_auth$epsilon_squared, label_eps2(eff_rq4_auth$epsilon_squared)))

tests_list[["rq4_raw"]] <- test_row(
  "RQ4", "Kruskal-Wallis (n>=100)", "content_type x time_of_day", "engagement (raw)",
  kw_rq4_raw$statistic, kw_rq4_raw$parameter, kw_rq4_raw$p.value,
  "epsilon_squared", eff_rq4_raw$epsilon_squared, label_eps2(eff_rq4_raw$epsilon_squared)
)
tests_list[["rq4_auth"]] <- test_row(
  "RQ4", "Kruskal-Wallis (n>=100)", "content_type x time_of_day", "eng_ratio_author",
  kw_rq4_auth$statistic, kw_rq4_auth$parameter, kw_rq4_auth$p.value,
  "epsilon_squared", eff_rq4_auth$epsilon_squared, label_eps2(eff_rq4_auth$epsilon_squared)
)


# =============================================================================
# SECTION 7: RQ5 — WHAT DO THE TOP 25% POSTS HAVE IN COMMON?
# =============================================================================
cat("--- SECTION 7: RQ5 — Top 25% vs Bottom 75% Posts ---\n")

run_chi_sq <- function(var_name, vec) {
  tbl <- table(vec, vk$top25)
  chi <- chisq.test(tbl)
  cv <- cramers_v(chi, tbl)
  min_exp <- min(chi$expected)
  cat(sprintf("RQ5 Chi-sq top25 vs %-12s: X2 = %.2f, df = %d, p = %.3e, V = %.4f (%s), min_exp = %.1f\n",
              var_name, chi$statistic, chi$parameter, chi$p.value,
              cv, label_cramers_v(cv, tbl), min_exp))
  list(
    row = test_row(
      "RQ5", "Chi-square independence", paste0("top25 vs ", var_name), "top25 flag",
      chi$statistic, chi$parameter, chi$p.value,
      "Cramers V", cv, label_cramers_v(cv, tbl)
    ),
    min_exp = min_exp
  )
}

chi_ct  <- run_chi_sq("content_type", vk$content_type)
chi_ht  <- run_chi_sq("has_hashtag",  vk$has_hashtag)
chi_tod <- run_chi_sq("time_of_day",  vk$time_of_day)
chi_wd  <- run_chi_sq("weekday",      vk$weekday)

tests_list[["rq5_ct"]]  <- chi_ct$row
tests_list[["rq5_ht"]]  <- chi_ht$row
tests_list[["rq5_tod"]] <- chi_tod$row
tests_list[["rq5_wd"]]  <- chi_wd$row

# Numeric profile: Top 25% vs Bottom 75%
num_profile <- function(col_vec, label) {
  t25 <- col_vec[vk$top25]
  b75 <- col_vec[!vk$top25]
  tibble(
    section       = "numeric_profile",
    feature       = label,
    level         = "median (IQR)",
    n_total       = sum(!is.na(col_vec)),
    n_top25       = sum(!is.na(t25)),
    top25_value   = round(median(t25, na.rm = TRUE), 3),
    bottom75_value = round(median(b75, na.rm = TRUE), 3),
    top25_iqr     = round(IQR(t25, na.rm = TRUE), 3),
    bottom75_iqr  = round(IQR(b75, na.rm = TRUE), 3),
    top25_rate_pct = NA_real_,
    share_in_top25_pct = NA_real_,
    share_in_bottom75_pct = NA_real_
  )
}

# Rate profile for logical feature has_hashtag
rate_ht <- tibble(
  section       = "rate_profile",
  feature       = "has_hashtag",
  level         = "% TRUE",
  n_total       = nrow(vk),
  n_top25       = sum(vk$top25),
  top25_value   = round(mean(vk$has_hashtag[vk$top25]) * 100, 2),
  bottom75_value = round(mean(vk$has_hashtag[!vk$top25]) * 100, 2),
  top25_iqr     = NA_real_,
  bottom75_iqr  = NA_real_,
  top25_rate_pct = round(mean(vk$top25[vk$has_hashtag]) * 100, 2),
  share_in_top25_pct = round(mean(vk$has_hashtag[vk$top25]) * 100, 2),
  share_in_bottom75_pct = round(mean(vk$has_hashtag[!vk$top25]) * 100, 2)
)

# Categorical share helper: shows both within-level top25 rate AND share of all top25 posts
cat_share <- function(var_sym, feature_name) {
  n_t25_all <- sum(vk$top25)
  n_b75_all <- sum(!vk$top25)
  vk %>%
    group_by(level = as.character({{ var_sym }})) %>%
    summarise(
      n_total        = n(),
      n_top25        = sum(top25),
      n_bottom75     = sum(!top25),
      top25_rate_pct = round(mean(top25) * 100, 2),
      .groups = "drop"
    ) %>%
    mutate(
      section               = "categorical_share",
      feature               = feature_name,
      top25_value           = NA_real_,
      bottom75_value        = NA_real_,
      top25_iqr             = NA_real_,
      bottom75_iqr          = NA_real_,
      share_in_top25_pct    = round(n_top25 / n_t25_all * 100, 2),
      share_in_bottom75_pct = round(n_bottom75 / n_b75_all * 100, 2)
    ) %>%
    select(section, feature, level, n_total, n_top25, top25_value, bottom75_value,
           top25_iqr, bottom75_iqr, top25_rate_pct, share_in_top25_pct, share_in_bottom75_pct)
}

rq5_comparison <- bind_rows(
  num_profile(vk$likes, "likes"),
  num_profile(vk$comments, "comments"),
  num_profile(vk$reposts, "reposts"),
  num_profile(vk$text_length, "text_length"),
  num_profile(vk$hashtag_count, "hashtag_count"),
  num_profile(vk$eng_ratio_author, "eng_ratio_author"),
  rate_ht,
  cat_share(content_type, "content_type"),
  cat_share(has_hashtag, "has_hashtag"),
  cat_share(time_of_day, "time_of_day"),
  cat_share(weekday, "weekday")
)

write_csv(rq5_comparison, file.path(out_dir, "rq5_top25_comparison.csv"))

# Also Wilcoxon rank-sum for text_length (non-NA) and eng_ratio_author: top25 vs bottom75
vk_txt <- vk %>% filter(!is.na(text_length))
wx_rq5_txt <- wilcox_r(vk_txt$text_length, vk_txt$top25)
wx_rq5_auth <- wilcox_r(vk$eng_ratio_author, vk$top25)

cat(sprintf("RQ5 Wilcoxon text_length (top25 vs bottom75, n=%d): Z = %.2f, p = %.3e, r = %.4f (%s)\n",
            nrow(vk_txt), wx_rq5_txt$Z, wx_rq5_txt$p_value, wx_rq5_txt$r, label_r(wx_rq5_txt$r)))
cat(sprintf("RQ5 Wilcoxon eng_ratio_author (top25 vs bottom75):  Z = %.2f, p = %.3e, r = %.4f (%s)\n",
            wx_rq5_auth$Z, wx_rq5_auth$p_value, wx_rq5_auth$r, label_r(wx_rq5_auth$r)))

tests_list[["rq5_txt"]] <- test_row(
  "RQ5", "Wilcoxon rank-sum", "top25 (text_length != NA)", "text_length",
  wx_rq5_txt$W, NA, wx_rq5_txt$p_value,
  "r (|Z|/sqrt(n))", wx_rq5_txt$r, label_r(wx_rq5_txt$r)
)
tests_list[["rq5_auth"]] <- test_row(
  "RQ5", "Wilcoxon rank-sum", "top25", "eng_ratio_author",
  wx_rq5_auth$W, NA, wx_rq5_auth$p_value,
  "r (|Z|/sqrt(n))", wx_rq5_auth$r, label_r(wx_rq5_auth$r)
)

cat("\nTop 25% Numeric Profile:\n")
print(rq5_comparison %>% filter(section %in% c("numeric_profile", "rate_profile")), width = Inf)
cat("\n")


# =============================================================================
# SECTION 8: CONSOLIDATED TEST SUMMARY TABLE
# =============================================================================
cat("--- SECTION 8: Consolidated Test Summary ---\n")

tests_summary <- bind_rows(tests_list)
write_csv(tests_summary, file.path(out_dir, "tests_summary.csv"))

print(tests_summary, n = Inf, width = Inf)

cat("\n=============================================================================\n")
cat("ALL FILES SAVED SUCCESSFULLY TO:", out_dir, "\n")
cat(paste(" -", sort(list.files(out_dir)), collapse = "\n"), "\n")
cat("=============================================================================\n")
