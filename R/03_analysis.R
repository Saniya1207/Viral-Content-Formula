# ==============================================================================
# Stage 3: Simple Statistical Analysis (Saniya Farooqui - 723)
# Uses ONLY standard beginner-friendly tidyverse + base R functions.
# Input: data/vk_posts_cleaned_english.csv (23,453 rows x 20 cols, 0 Cyrillic)
# ==============================================================================

library(tidyverse)
dir.create("findings/tables", recursive = TRUE, showWarnings = FALSE)

# 1. Load the 100% English cleaned dataset
df <- read_csv("data/vk_posts_cleaned_english.csv", show_col_types = FALSE) |>
  mutate(
    time_of_day = factor(time_of_day, levels = c("Morning", "Afternoon", "Evening", "Night")),
    weekday     = factor(weekday, levels = c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"))
  )

cat("Loaded data/vk_posts_cleaned_english.csv:", nrow(df), "rows x", ncol(df), "cols\n")

# 2. Author-normalization (because follower count is missing!)
# Divide each post's engagement by its own author's median engagement.
# 1.0 = exactly at that author's typical post.
author_summary <- df |>
  group_by(author_id) |>
  summarise(
    author_n_posts      = n(),
    author_median_eng   = median(engagement),
    author_iqr_eng      = IQR(engagement),
    author_q1_eng       = quantile(engagement, 0.25),
    author_q3_eng       = quantile(engagement, 0.75),
    author_min_eng      = min(engagement),
    author_max_eng      = max(engagement),
    author_top25_rate_pct = round(mean(top25) * 100, 2),
    .groups = "drop"
  ) |>
  arrange(desc(author_median_eng))

df <- df |>
  left_join(author_summary |> select(author_id, author_median_eng), by = "author_id") |>
  mutate(eng_ratio_author = engagement / author_median_eng)

write_csv(author_summary, "findings/tables/author_summary.csv")

# Helper: simple Cramér's V formula for Chi-square effect size
cramers_v <- function(chi_res, tbl) {
  n <- sum(tbl)
  k <- min(nrow(tbl), ncol(tbl)) - 1
  round(sqrt(unname(chi_res$statistic) / (n * k)), 4)
}

# ------------------------------------------------------------------------------
# RQ1: Which content type has the highest engagement?
# ------------------------------------------------------------------------------
rq1 <- df |>
  group_by(content_type) |>
  summarise(
    n                       = n(),
    pct                     = round(n() / nrow(df) * 100, 2),
    median_eng              = median(engagement),
    iqr_eng                 = IQR(engagement),
    q1_eng                  = quantile(engagement, 0.25),
    q3_eng                  = quantile(engagement, 0.75),
    median_likes            = median(likes),
    median_comments         = median(comments),
    median_reposts          = median(reposts),
    top25_rate_pct          = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author    = round(IQR(eng_ratio_author), 3),
    small_group             = n() < 100,
    .groups = "drop"
  ) |>
  arrange(desc(median_eng))

kw_rq1_raw    <- kruskal.test(engagement ~ content_type, data = df)
kw_rq1_author <- kruskal.test(eng_ratio_author ~ content_type, data = df)

# Epsilon-squared effect size: H / (N - 1)
eps2_rq1_raw    <- unname(kw_rq1_raw$statistic) / (nrow(df) - 1)
eps2_rq1_author <- unname(kw_rq1_author$statistic) / (nrow(df) - 1)

cat("\n--- RQ1: Content Type ---\n")
print(rq1)
cat(sprintf("KW raw: H=%.2f, p=%.2e, eps2=%.4f\n", kw_rq1_raw$statistic, kw_rq1_raw$p.value, eps2_rq1_raw))
cat(sprintf("KW author: H=%.2f, p=%.2e, eps2=%.4f\n", kw_rq1_author$statistic, kw_rq1_author$p.value, eps2_rq1_author))

write_csv(rq1, "findings/tables/rq1_content_type_summary.csv")

# Pairwise comparisons (BH correction reduces false positives)
pw_rq1_raw    <- pairwise.wilcox.test(df$engagement, df$content_type, p.adjust.method = "BH")
pw_rq1_author <- pairwise.wilcox.test(df$eng_ratio_author, df$content_type, p.adjust.method = "BH")
write_csv(as_tibble(pw_rq1_raw$p.value, rownames = "group1"), "findings/tables/rq1_pairwise_raw.csv")
write_csv(as_tibble(pw_rq1_author$p.value, rownames = "group1"), "findings/tables/rq1_pairwise_author.csv")

# ------------------------------------------------------------------------------
# RQ2: Do posts with hashtags perform differently, and does the number matter?
# ------------------------------------------------------------------------------
rq2_has <- df |>
  group_by(has_hashtag) |>
  summarise(
    n                       = n(),
    pct                     = round(n() / nrow(df) * 100, 2),
    median_eng              = median(engagement),
    iqr_eng                 = IQR(engagement),
    q1_eng                  = quantile(engagement, 0.25),
    q3_eng                  = quantile(engagement, 0.75),
    top25_rate_pct          = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author    = round(IQR(eng_ratio_author), 3),
    .groups = "drop"
  )

w_rq2_raw    <- wilcox.test(engagement ~ has_hashtag, data = df)
w_rq2_author <- wilcox.test(eng_ratio_author ~ has_hashtag, data = df)
sp_raw       <- cor.test(df$hashtag_count, df$engagement, method = "spearman", exact = FALSE)
sp_author    <- cor.test(df$hashtag_count, df$eng_ratio_author, method = "spearman", exact = FALSE)

# Hashtag count summary (0, 1, 2+)
rq2_count <- df |>
  mutate(hashtag_bucket = if_else(hashtag_count >= 2, "2+", as.character(hashtag_count))) |>
  group_by(group_value = hashtag_bucket) |>
  summarise(
    n                       = n(),
    pct                     = round(n() / nrow(df) * 100, 2),
    median_eng              = median(engagement),
    iqr_eng                 = IQR(engagement),
    top25_rate_pct          = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    small_group_lt30        = n() < 30,
    .groups = "drop"
  )

cat("\n--- RQ2: Hashtags ---\n")
print(rq2_has)
cat(sprintf("Wilcoxon raw: p=%.2e | Wilcoxon author: p=%.4f\n", w_rq2_raw$p.value, w_rq2_author$p.value))
cat(sprintf("Spearman raw: rho=%.4f (p=%.2e) | author: rho=%.4f (p=%.4f)\n",
            sp_raw$estimate, sp_raw$p.value, sp_author$estimate, sp_author$p.value))

write_csv(rq2_has, "findings/tables/rq2_has_hashtag_summary.csv")
write_csv(rq2_count, "findings/tables/rq2_hashtag_count_summary.csv")

# ------------------------------------------------------------------------------
# RQ3: Which time of day and weekday perform best? (Timezone UNVERIFIED)
# ------------------------------------------------------------------------------
rq3_tod <- df |>
  group_by(time_of_day) |>
  summarise(
    n = n(), pct = round(n() / nrow(df) * 100, 2),
    median_eng = median(engagement), iqr_eng = IQR(engagement),
    top25_rate_pct = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author = round(IQR(eng_ratio_author), 3),
    .groups = "drop"
  )

rq3_day <- df |>
  group_by(weekday) |>
  summarise(
    n = n(), pct = round(n() / nrow(df) * 100, 2),
    median_eng = median(engagement), iqr_eng = IQR(engagement),
    top25_rate_pct = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author = round(IQR(eng_ratio_author), 3),
    .groups = "drop"
  )

kw_tod_raw    <- kruskal.test(engagement ~ time_of_day, data = df)
kw_tod_author <- kruskal.test(eng_ratio_author ~ time_of_day, data = df)
kw_day_raw    <- kruskal.test(engagement ~ weekday, data = df)
kw_day_author <- kruskal.test(eng_ratio_author ~ weekday, data = df)

write_csv(rq3_tod, "findings/tables/rq3_time_of_day_summary.csv")
write_csv(rq3_day, "findings/tables/rq3_weekday_summary.csv")

# ------------------------------------------------------------------------------
# RQ4: Which content type + time combination performs best? (n >= 100 only)
# ------------------------------------------------------------------------------
rq4 <- df |>
  group_by(content_type, time_of_day) |>
  summarise(
    n = n(),
    median_eng = median(engagement), iqr_eng = IQR(engagement),
    top25_rate_pct = round(mean(top25) * 100, 2),
    median_eng_ratio_author = round(median(eng_ratio_author), 3),
    iqr_eng_ratio_author = round(IQR(eng_ratio_author), 3),
    reliable_group = n() >= 100,
    .groups = "drop"
  ) |>
  arrange(desc(reliable_group), desc(median_eng))

df_rel <- df |>
  inner_join(rq4 |> filter(reliable_group) |> select(content_type, time_of_day),
             by = c("content_type", "time_of_day")) |>
  mutate(combo = paste(content_type, time_of_day, sep = " x "))

kw_rq4_raw    <- kruskal.test(engagement ~ combo, data = df_rel)
kw_rq4_author <- kruskal.test(eng_ratio_author ~ combo, data = df_rel)

write_csv(rq4, "findings/tables/rq4_combo_summary.csv")

# ------------------------------------------------------------------------------
# RQ5: What do the top 25% posts have in common? (NON-CIRCULAR features only!)
# Note: likes, comments, reposts, and eng_ratio_author define engagement/top25,
# so we do NOT treat them as findings here.
# ------------------------------------------------------------------------------
tbl_ct  <- table(df$top25, df$content_type)
tbl_tag <- table(df$top25, df$has_hashtag)
tbl_tod <- table(df$top25, df$time_of_day)
tbl_day <- table(df$top25, df$weekday)

chi_ct  <- chisq.test(tbl_ct)
chi_tag <- chisq.test(tbl_tag)
chi_tod <- chisq.test(tbl_tod)
chi_day <- chisq.test(tbl_day)
w_len   <- wilcox.test(text_length ~ top25, data = df)

rq5_shares <- df |>
  group_by(content_type) |>
  summarise(
    n_total = n(),
    n_top25 = sum(top25),
    top25_rate_pct = round(mean(top25) * 100, 2),
    .groups = "drop"
  ) |>
  arrange(desc(top25_rate_pct))

write_csv(rq5_shares, "findings/tables/rq5_top25_content_type.csv")

# Save one clean summary table of all hypothesis tests
tests_summary <- tibble(
  rq = c("RQ1","RQ1","RQ2","RQ2","RQ2","RQ2","RQ3","RQ3","RQ3","RQ3","RQ4","RQ4","RQ5","RQ5","RQ5","RQ5","RQ5"),
  test = c(
    "Kruskal-Wallis","Kruskal-Wallis",
    "Wilcoxon rank-sum","Wilcoxon rank-sum",
    "Spearman correlation","Spearman correlation",
    "Kruskal-Wallis","Kruskal-Wallis","Kruskal-Wallis","Kruskal-Wallis",
    "Kruskal-Wallis (n>=100)","Kruskal-Wallis (n>=100)",
    "Chi-square","Chi-square","Chi-square","Chi-square","Wilcoxon rank-sum"
  ),
  variable = c(
    "content_type","content_type",
    "has_hashtag","has_hashtag",
    "hashtag_count","hashtag_count",
    "time_of_day","time_of_day","weekday","weekday",
    "content x time","content x time",
    "top25 vs content_type","top25 vs has_hashtag","top25 vs time_of_day","top25 vs weekday","top25 vs text_length"
  ),
  metric = c(
    "raw","author_ratio","raw","author_ratio","raw","author_ratio",
    "raw","author_ratio","raw","author_ratio","raw","author_ratio",
    "top25","top25","top25","top25","text_length"
  ),
  p_value = c(
    kw_rq1_raw$p.value, kw_rq1_author$p.value,
    w_rq2_raw$p.value, w_rq2_author$p.value,
    sp_raw$p.value, sp_author$p.value,
    kw_tod_raw$p.value, kw_tod_author$p.value,
    kw_day_raw$p.value, kw_day_author$p.value,
    kw_rq4_raw$p.value, kw_rq4_author$p.value,
    chi_ct$p.value, chi_tag$p.value, chi_tod$p.value, chi_day$p.value, w_len$p.value
  ),
  effect_metric = c(
    "epsilon_sq","epsilon_sq",
    "see Spearman rho","see Spearman rho",
    "Spearman rho","Spearman rho",
    "epsilon_sq","epsilon_sq","epsilon_sq","epsilon_sq",
    "epsilon_sq","epsilon_sq",
    "Cramers V","Cramers V","Cramers V","Cramers V","-"
  ),
  effect_value = round(c(
    eps2_rq1_raw, eps2_rq1_author,
    abs(sp_raw$estimate), abs(sp_author$estimate),
    sp_raw$estimate, sp_author$estimate,
    unname(kw_tod_raw$statistic) / (nrow(df) - 1),
    unname(kw_tod_author$statistic) / (nrow(df) - 1),
    unname(kw_day_raw$statistic) / (nrow(df) - 1),
    unname(kw_day_author$statistic) / (nrow(df) - 1),
    unname(kw_rq4_raw$statistic) / (nrow(df_rel) - 1),
    unname(kw_rq4_author$statistic) / (nrow(df_rel) - 1),
    cramers_v(chi_ct, tbl_ct),
    cramers_v(chi_tag, tbl_tag),
    cramers_v(chi_tod, tbl_tod),
    cramers_v(chi_day, tbl_day),
    NA
  ), 4)
)

write_csv(tests_summary, "findings/tables/tests_summary.csv")
cat("\nSimple analysis complete! Saved tables to findings/tables/\n")
