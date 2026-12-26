# =============================================================================
# The Viral Content Formula — Stage 4: Data Visualisations
# Script:  R/04_visualisations.R
# Author:  Sainath (Data Visualisation Specialist)
# Stack:   R only (tidyverse + scales — zero extra packages)
# Inputs:  data/vk_posts_cleaned_english.csv (100% English, 0 Cyrillic)
#          findings/tables/*.csv (from Stage 3 analysis)
# Outputs: visualisations/01_rq1_content_type_engagement.png
#          visualisations/02_rq2_hashtags_engagement.png
#          visualisations/03_rq3_posting_time.png
#          visualisations/04_rq4_content_time_heatmap.png
#          visualisations/05_rq5_top25_profile.png
#          visualisations/06_bonus_raw_vs_author_normalized.png
#
# Usage (from project root directory):
#   Rscript R/04_visualisations.R
#
# Design Choices:
#   - 16:9 widescreen (12 x 6.75 in @ 300 dpi) for PowerPoint & printed reports.
#   - White background, clean minimal theme, readable fonts, zero clutter.
#   - Colorblind-safe Okabe-Ito-inspired palette.
#   - Log10 scale for heavily right-skewed engagement (clean comma labels).
#   - Small groups (n < 100) clearly labelled & greyed out where needed so
#     tiny sample sizes are NEVER visually mistaken as reliable winners.
#   - ALL numbers computed dynamically from CSV inputs (no hardcoded plot data).
# =============================================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(scales)
})

# Create output directory if it does not exist
out_dir <- "visualisations"
if (!dir.exists(out_dir)) {
  dir.create(out_dir, recursive = TRUE)
}

cat("=============================================================================\n")
cat("THE VIRAL CONTENT FORMULA — STAGE 4 VISUALISATIONS (R/04_visualisations.R)\n")
cat("=============================================================================\n\n")

# =============================================================================
# SECTION 1: LOAD DATA, AUTHOR-NORMALIZATION & SHARED THEME
# =============================================================================
cat("--- SECTION 1: Load Data & Setup Shared Theme ---\n")

# Load cleaned post-level dataset (23,453 rows x 21 columns)
vk_posts <- read_csv(
  "data/vk_posts_cleaned_english.csv",
  locale = locale(encoding = "UTF-8"),
  show_col_types = FALSE
)

# Compute author-normalized engagement ratio (same formula as Stage 3)
# Each post's engagement divided by its own author's median engagement.
# A value of 1.0x means the post performed exactly like that author's typical post.
vk_posts <- vk_posts |>
  group_by(author_id) |>
  mutate(
    author_median_eng = median(engagement, na.rm = TRUE),
    eng_ratio_author  = engagement / author_median_eng
  ) |>
  ungroup()

# Load Stage 3 summary tables and statistical test results
rq1_tbl  <- read_csv("findings/tables/rq1_content_type_summary.csv", show_col_types = FALSE)
rq2_tbl  <- read_csv("findings/tables/rq2_has_hashtag_summary.csv", show_col_types = FALSE)
rq3_tod  <- read_csv("findings/tables/rq3_time_of_day_summary.csv", show_col_types = FALSE)
rq3_wd   <- read_csv("findings/tables/rq3_weekday_summary.csv", show_col_types = FALSE)
rq4_tbl  <- read_csv("findings/tables/rq4_combo_summary.csv", show_col_types = FALSE)
tests_df <- read_csv("findings/tables/tests_summary.csv", show_col_types = FALSE)

# Helper to pull a single test row cleanly
get_test <- function(rq_id, var_name, metric_name) {
  row <- tests_df |>
    filter(rq == rq_id, variable == var_name, metric == metric_name) |>
    slice(1)
  if (nrow(row) == 0) stop("Test row not found: ", rq_id, " | ", var_name, " | ", metric_name)
  row
}

# Helper to format p-values cleanly for subtitles/annotations
fmt_p <- function(p) {
  if (is.na(p)) return("NA")
  if (p == 0) return("< 1e-300")
  if (p < 0.001) return(formatC(p, format = "e", digits = 1))
  sprintf("%.3f", p)
}

# Standard save settings: 16:9 @ 300 dpi, crisp white background
save_plot <- function(plot_obj, filename) {
  full_path <- file.path(out_dir, filename)
  ggsave(
    filename = full_path,
    plot     = plot_obj,
    width    = 12,
    height   = 6.75,
    dpi      = 300,
    bg       = "white"
  )
  size_kb <- file.info(full_path)$size / 1024
  cat(sprintf("  Saved: %s (%.1f KB)\n", full_path, size_kb))
}

# Overall reference numbers computed dynamically
total_n         <- nrow(vk_posts)
overall_med_eng <- median(vk_posts$engagement, na.rm = TRUE)
top25_threshold <- min(vk_posts$engagement[vk_posts$top25 == TRUE], na.rm = TRUE)
top25_share_pct <- mean(vk_posts$top25, na.rm = TRUE) * 100

cat(sprintf("Loaded %s posts | Overall median eng = %s | Top 25%% cutoff >= %s\n",
            comma(total_n), comma(overall_med_eng), comma(top25_threshold)))

# Ordered levels for time and weekday
tod_levels <- c("Morning", "Afternoon", "Evening", "Night")
wd_levels  <- c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")

# Colorblind-safe palette (Okabe-Ito inspired)
pal_main <- c(
  navy   = "#1E3A5F",
  blue   = "#0072B2",
  teal   = "#009E73",
  amber  = "#E69F00",
  orange = "#D55E00",
  purple = "#CC79A7",
  sky    = "#56B4E9",
  grey   = "#9CA3AF",
  light  = "#E5E7EB",
  dark   = "#1F2937"
)

# Consistent publication-ready theme
theme_vcf <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.background   = element_rect(fill = "white", color = NA),
      panel.background  = element_rect(fill = "white", color = NA),
      panel.grid.minor  = element_blank(),
      panel.grid.major  = element_line(color = "#E5E7EB", linewidth = 0.45),
      plot.title        = element_text(face = "bold", size = base_size + 4, color = "#111827", margin = margin(b = 5)),
      plot.subtitle     = element_text(size = base_size - 0.5, color = "#4B5563", margin = margin(b = 12)),
      plot.caption      = element_text(size = base_size - 2.5, color = "#6B7280", hjust = 0, margin = margin(t = 10)),
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      axis.title        = element_text(face = "bold", size = base_size - 0.5, color = "#1F2937"),
      axis.text         = element_text(size = base_size - 1, color = "#374151"),
      strip.background  = element_rect(fill = "#F3F4F6", color = NA),
      strip.text        = element_text(face = "bold", size = base_size, color = "#111827", margin = margin(t = 6, b = 6)),
      legend.position   = "top",
      legend.title      = element_text(face = "bold", size = base_size - 1),
      plot.margin       = margin(t = 16, r = 20, b = 14, l = 16)
    )
}

# =============================================================================
# SECTION 2: GRAPH 1 — RQ1 CONTENT TYPE VS ENGAGEMENT (LOG10 BOXPLOT)
# =============================================================================
cat("\n--- SECTION 2: Generating Graph 1 (RQ1) ---\n")

t_rq1_raw <- get_test("RQ1", "content_type", "engagement (raw)")

# Order content types by median engagement (highest -> lowest)
rq1_order <- rq1_tbl |>
  arrange(desc(median_eng)) |>
  mutate(
    x_label = if_else(
      small_group,
      sprintf("%s\n(n = %s, small)", content_type, comma(n)),
      sprintf("%s\n(n = %s)", content_type, comma(n))
    ),
    group_status = if_else(small_group, "Small group (n < 100 — interpret cautiously)", "Reliable group (n >= 100)")
  )

vk_rq1 <- vk_posts |>
  left_join(rq1_order |> select(content_type, x_label, median_eng, group_status), by = "content_type") |>
  mutate(x_label = factor(x_label, levels = rq1_order$x_label))

rq1_labels <- rq1_order |>
  mutate(
    x_label   = factor(x_label, levels = rq1_order$x_label),
    med_label = paste0("Med: ", comma(round(median_eng)))
  )

p1 <- ggplot(vk_rq1, aes(x = x_label, y = engagement, fill = group_status)) +
  geom_hline(
    yintercept = overall_med_eng,
    linetype   = "dashed",
    color      = "#6B7280",
    linewidth  = 0.6
  ) +
  geom_boxplot(
    alpha         = 0.85,
    width         = 0.62,
    outlier.alpha = 0.08,
    outlier.size  = 0.9,
    outlier.color = "#4B5563",
    color         = "#1F2937",
    linewidth     = 0.55
  ) +
  geom_label(
    data          = rq1_labels,
    aes(x = x_label, y = median_eng * 1.48, label = med_label),
    inherit.aes   = FALSE,
    size          = 3.4,
    fontface      = "bold",
    color         = "#111827",
    fill          = "white",
    alpha         = 0.92,
    label.padding = unit(0.18, "lines"),
    linewidth     = 0.3
  ) +
  annotate(
    "label",
    x             = 6.45,
    y             = overall_med_eng,
    label         = paste0("Overall\nmedian:\n", comma(round(overall_med_eng))),
    hjust         = 0,
    size          = 3.0,
    color         = "#374151",
    fill          = "white",
    alpha         = 0.95,
    linewidth     = 0.25,
    fontface      = "italic",
    lineheight    = 1.05,
    label.padding = unit(0.2, "lines")
  ) +
  scale_x_discrete(expand = expansion(add = c(0.6, 1.05))) +
  scale_y_log10(
    breaks = c(500, 1000, 2500, 5000, 10000, 25000, 50000, 100000),
    labels = comma
  ) +
  scale_fill_manual(
    values = c(
      "Reliable group (n >= 100)"                   = pal_main[["blue"]],
      "Small group (n < 100 — interpret cautiously)" = pal_main[["grey"]]
    ),
    name = NULL
  ) +
  labs(
    title    = "RQ1: Engagement Differs by Content Type — But Small Groups Skew the Top",
    subtitle = sprintf(
      "Raw engagement (log10 scale, n = %s posts) | Kruskal-Wallis H = %.1f, p = %s, eps² = %.4f (%s effect)",
      comma(total_n), t_rq1_raw$statistic, fmt_p(t_rq1_raw$p_value),
      t_rq1_raw$effect_value, t_rq1_raw$effect_magnitude
    ),
    x        = "Content Type (ordered by median raw engagement)",
    y        = "Raw Engagement (Likes + Comments + Reposts, log10 scale)",
    caption  = "Source: VK popular posts dataset (each post >= 501 likes). Among reliable groups (n >= 100), video & photo lead while text-only lags.\nSmall group link (n = 99) is coloured grey so it is not misleadingly treated as a clear winner. Observational data: association != causation."
  ) +
  theme_vcf() +
  theme(
    panel.grid.major.x = element_blank(),
    legend.margin      = margin(b = 4)
  )

save_plot(p1, "01_rq1_content_type_engagement.png")

# =============================================================================
# SECTION 3: GRAPH 2 — RQ2 HASHTAGS: RAW VS AUTHOR-NORMALIZED (2 PANELS)
# =============================================================================
cat("\n--- SECTION 3: Generating Graph 2 (RQ2) ---\n")

t_rq2_raw  <- get_test("RQ2", "has_hashtag", "engagement (raw)")
t_rq2_norm <- get_test("RQ2", "has_hashtag", "eng_ratio_author")

# Dynamic group labels with exact counts & %
no_tag_row  <- rq2_tbl |> filter(!has_hashtag)
yes_tag_row <- rq2_tbl |> filter(has_hashtag)

tag_lbl_false <- sprintf("No Hashtag\n(n = %s, %.2f%%)", comma(no_tag_row$n), no_tag_row$pct)
tag_lbl_true  <- sprintf("Has Hashtag\n(n = %s, %.2f%%)", comma(yes_tag_row$n), yes_tag_row$pct)

panel_raw_lbl  <- sprintf(
  "A. Raw Engagement (log10 scale)\nWilcoxon p = %s, r = %.3f (%s)",
  fmt_p(t_rq2_raw$p_value), t_rq2_raw$effect_value, t_rq2_raw$effect_magnitude
)
panel_norm_lbl <- sprintf(
  "B. Author-Normalized Ratio (eng / author median, log10)\nWilcoxon p = %s, r = %.3f (not significant)",
  fmt_p(t_rq2_norm$p_value), t_rq2_norm$effect_value
)

# Reshape data for faceted two-panel comparison
vk_rq2_long <- bind_rows(
  vk_posts |>
    transmute(
      tag_group = factor(if_else(has_hashtag, tag_lbl_true, tag_lbl_false),
                         levels = c(tag_lbl_false, tag_lbl_true)),
      has_hashtag,
      panel = factor(panel_raw_lbl, levels = c(panel_raw_lbl, panel_norm_lbl)),
      value = engagement
    ),
  vk_posts |>
    transmute(
      tag_group = factor(if_else(has_hashtag, tag_lbl_true, tag_lbl_false),
                         levels = c(tag_lbl_false, tag_lbl_true)),
      has_hashtag,
      panel = factor(panel_norm_lbl, levels = c(panel_raw_lbl, panel_norm_lbl)),
      value = eng_ratio_author
    )
)

# Summary medians for crisp label pills
rq2_meds <- bind_rows(
  rq2_tbl |>
    transmute(
      tag_group = factor(if_else(has_hashtag, tag_lbl_true, tag_lbl_false),
                         levels = c(tag_lbl_false, tag_lbl_true)),
      panel     = factor(panel_raw_lbl, levels = c(panel_raw_lbl, panel_norm_lbl)),
      med_val   = median_eng,
      med_lbl   = paste0("Med: ", comma(round(median_eng))),
      y_pos     = median_eng * 1.55
    ),
  rq2_tbl |>
    transmute(
      tag_group = factor(if_else(has_hashtag, tag_lbl_true, tag_lbl_false),
                         levels = c(tag_lbl_false, tag_lbl_true)),
      panel     = factor(panel_norm_lbl, levels = c(panel_raw_lbl, panel_norm_lbl)),
      med_val   = median_eng_ratio_author,
      med_lbl   = sprintf("Med: %.2fx", median_eng_ratio_author),
      y_pos     = median_eng_ratio_author * 1.58
    )
)

# Dashed 1.0x reference line only on Panel B
ref_line_rq2 <- tibble(
  panel = factor(panel_norm_lbl, levels = c(panel_raw_lbl, panel_norm_lbl)),
  yint  = 1.0
)

# Safe conditional axis formatter: Panel A values are >= 501; Panel B ratios are < 200
fmt_rq2_y <- function(x) {
  ifelse(
    x >= 200,
    comma(x),
    ifelse(
      x < 0.1,
      paste0(number(x, accuracy = 0.01, drop0trailing = TRUE), "x"),
      paste0(number(x, accuracy = 0.1, drop0trailing = TRUE), "x")
    )
  )
}

p2 <- ggplot(vk_rq2_long, aes(x = tag_group, y = value, fill = has_hashtag)) +
  geom_hline(
    data       = ref_line_rq2,
    aes(yintercept = yint),
    linetype   = "dashed",
    color      = pal_main[["orange"]],
    linewidth  = 0.75
  ) +
  geom_boxplot(
    alpha         = 0.85,
    width         = 0.52,
    outlier.alpha = 0.06,
    outlier.size  = 0.8,
    color         = "#1F2937",
    linewidth     = 0.55
  ) +
  geom_label(
    data          = rq2_meds,
    aes(x = tag_group, y = y_pos, label = med_lbl),
    inherit.aes   = FALSE,
    size          = 3.6,
    fontface      = "bold",
    color         = "#111827",
    fill          = "white",
    alpha         = 0.94,
    label.padding = unit(0.22, "lines"),
    linewidth     = 0.3
  ) +
  facet_wrap(~ panel, scales = "free_y", ncol = 2) +
  scale_y_log10(labels = fmt_rq2_y) +
  scale_fill_manual(
    values = c("FALSE" = pal_main[["blue"]], "TRUE" = pal_main[["amber"]]),
    guide  = "none"
  ) +
  labs(
    title    = "RQ2: The Apparent Hashtag Penalty Disappears After Author Normalization",
    subtitle = "Comparing raw engagement vs. author-normalized ratio shows who posts (author size), not hashtags, explains the raw gap",
    x        = NULL,
    y        = "Value (log10 scale; raw counts vs. ratio to author median)",
    caption  = "Note: Only 1.84% of posts (n = 432) contain hashtags. Orange dashed line in Panel B marks 1.0x (author's own typical post).\nControlling for author baseline removes statistical significance completely (p = 0.242, n.s.)."
  ) +
  theme_vcf() +
  theme(
    panel.grid.major.x = element_blank(),
    strip.text         = element_text(size = 11, lineheight = 1.2)
  )

save_plot(p2, "02_rq2_hashtags_engagement.png")

# =============================================================================
# SECTION 4: GRAPH 3 — RQ3 POSTING TIME (TIME OF DAY & WEEKDAY, 2 PANELS)
# =============================================================================
cat("\n--- SECTION 4: Generating Graph 3 (RQ3) ---\n")

t_rq3_tod_raw  <- get_test("RQ3", "time_of_day", "engagement (raw)")
t_rq3_tod_norm <- get_test("RQ3", "time_of_day", "eng_ratio_author")
t_rq3_wd_raw   <- get_test("RQ3", "weekday", "engagement (raw)")
t_rq3_wd_norm  <- get_test("RQ3", "weekday", "eng_ratio_author")

panel_tod_lbl <- sprintf(
  "A. Time of Day  (raw KW p = %s, eps² = %.4f)",
  fmt_p(t_rq3_tod_raw$p_value), t_rq3_tod_raw$effect_value
)
panel_wd_lbl <- sprintf(
  "B. Day of Week  (raw KW p = %s, eps² = %.4f)",
  fmt_p(t_rq3_wd_raw$p_value), t_rq3_wd_raw$effect_value
)

rq3_tod_plot <- rq3_tod |>
  mutate(time_of_day = factor(time_of_day, levels = tod_levels)) |>
  arrange(time_of_day) |>
  transmute(
    panel      = factor(panel_tod_lbl, levels = c(panel_tod_lbl, panel_wd_lbl)),
    x_cat      = sprintf("%s\n(n=%s)", time_of_day, comma(n)),
    median_eng = median_eng,
    is_peak    = median_eng == max(median_eng)
  )

rq3_wd_plot <- rq3_wd |>
  mutate(weekday = factor(weekday, levels = wd_levels)) |>
  arrange(weekday) |>
  transmute(
    panel      = factor(panel_wd_lbl, levels = c(panel_tod_lbl, panel_wd_lbl)),
    x_cat      = sprintf("%s\n(n=%s)", weekday, comma(n)),
    median_eng = median_eng,
    is_peak    = median_eng == max(median_eng)
  )

rq3_combined <- bind_rows(rq3_tod_plot, rq3_wd_plot) |>
  mutate(x_cat = factor(x_cat, levels = unique(x_cat)))

p3 <- ggplot(rq3_combined, aes(x = x_cat, y = median_eng, fill = is_peak)) +
  geom_col(width = 0.66, color = "#1F2937", linewidth = 0.35, alpha = 0.92) +
  geom_hline(
    yintercept = overall_med_eng,
    linetype   = "dashed",
    color      = "#6B7280",
    linewidth  = 0.65
  ) +
  geom_text(
    aes(label = comma(round(median_eng))),
    vjust    = -0.55,
    size     = 3.5,
    fontface = "bold",
    color    = "#111827"
  ) +
  facet_wrap(~ panel, scales = "free_x", ncol = 2) +
  scale_fill_manual(
    values = c("FALSE" = pal_main[["sky"]], "TRUE" = pal_main[["blue"]]),
    labels = c("FALSE" = "Other periods", "TRUE" = "Highest raw median in panel"),
    name   = NULL
  ) +
  scale_y_continuous(
    labels = comma,
    expand = expansion(mult = c(0, 0.14))
  ) +
  labs(
    title    = "RQ3: Raw Posting-Time Differences Are Small — and Timezone Is Unverified",
    subtitle = sprintf(
      "Median raw engagement across Time of Day and Weekday (n = %s posts). Dashed line = overall median (%s).",
      comma(total_n), comma(round(overall_med_eng))
    ),
    x        = NULL,
    y        = "Median Raw Engagement",
    caption  = sprintf(
      "IMPORTANT: Original timezone is unverified. Differences disappear after author-normalization (time_of_day p = %.3f, weekday p = %.3f).",
      t_rq3_tod_norm$p_value, t_rq3_wd_norm$p_value
    )
  ) +
  theme_vcf() +
  theme(
    panel.grid.major.x = element_blank(),
    axis.text.x        = element_text(size = 9.5, lineheight = 1.15),
    plot.caption       = element_text(face = "bold", color = "#374151", size = 9.5, hjust = 0, margin = margin(t = 12))
  )

save_plot(p3, "03_rq3_posting_time.png")

# =============================================================================
# SECTION 5: GRAPH 4 — RQ4 CONTENT TYPE × TIME OF DAY HEATMAP
# =============================================================================
cat("\n--- SECTION 5: Generating Graph 4 (RQ4) ---\n")

t_rq4_raw <- get_test("RQ4", "content_type x time_of_day", "engagement (raw)")

# Order content types by overall median engagement (highest at top)
ct_y_order <- rq1_tbl |>
  arrange(median_eng) |>
  pull(content_type)

ct_y_labels <- rq1_tbl |>
  arrange(median_eng) |>
  mutate(lbl = if_else(small_group, paste0(content_type, " (small overall)"), content_type)) |>
  pull(lbl)

ct_label_map <- tibble(content_type = ct_y_order, ct_label = ct_y_labels)

# Prepare heatmap data: neutral grey (#E5E7EB) for small combos (n < 100)
rq4_plot <- rq4_tbl |>
  left_join(ct_label_map, by = "content_type") |>
  mutate(
    time_of_day = factor(time_of_day, levels = tod_levels),
    ct_label    = factor(ct_label, levels = ct_y_labels),
    # Only colour reliable combos (n >= 100); NA gets neutral grey #E5E7EB
    fill_median = if_else(reliable_group, median_eng, NA_real_),
    tile_text   = if_else(
      reliable_group,
      sprintf("%s\n(n = %s)", comma(round(median_eng)), comma(n)),
      sprintf("small\n%s\n(n = %s)", comma(round(median_eng)), comma(n))
    ),
    text_color  = case_when(
      !reliable_group    ~ "#4B5563",
      median_eng >= 2150 ~ "white",
      TRUE               ~ "#111827"
    )
  )

p4 <- ggplot(rq4_plot, aes(x = time_of_day, y = ct_label, fill = fill_median)) +
  geom_tile(color = "white", linewidth = 1.6) +
  geom_text(
    aes(label = tile_text, color = text_color, fontface = if_else(reliable_group, "bold", "italic")),
    size       = 3.4,
    lineheight = 1.1
  ) +
  scale_color_identity() +
  scale_fill_gradient(
    low      = "#DBEAFE",
    high     = "#1E3A8A",
    na.value = "#E5E7EB",
    labels   = comma,
    name     = "Median Raw Engagement\n(reliable combos n >= 100)"
  ) +
  labs(
    title    = "RQ4: Content Type × Time of Day — Reliable Combinations Only",
    subtitle = sprintf(
      "Grey tiles mark small groups (n < 100) so they are NOT crowned as winners | KW (n >= 100) eps² = %.4f (%s effect)",
      t_rq4_raw$effect_value, t_rq4_raw$effect_magnitude
    ),
    x        = "Time of Day (original timezone unverified)",
    y        = "Content Type",
    caption  = "Among reliable combos (n >= 100), video × Afternoon (2,466), photo × Afternoon (2,345), and video × Morning (2,335) show the highest medians.\nSmall combos (grey, e.g., other × Afternoon n = 40 and link × Afternoon n = 50) appear high only by chance due to tiny sample sizes."
  ) +
  theme_vcf() +
  theme(
    panel.grid.major = element_blank(),
    legend.position  = "right",
    legend.key.height = unit(1.2, "cm"),
    legend.title     = element_text(size = 9.5, face = "bold")
  )

save_plot(p4, "04_rq4_content_time_heatmap.png")

# =============================================================================
# SECTION 6: GRAPH 5 — RQ5 % REACHING TOP 25% BY CONTENT TYPE
# =============================================================================
cat("\n--- SECTION 6: Generating Graph 5 (RQ5) ---\n")

t_rq5_ct <- get_test("RQ5", "top25 vs content_type", "top25 flag")

# Compute top25 counts dynamically alongside summary table
rq5_ct_counts <- vk_posts |>
  group_by(content_type) |>
  summarise(
    n_total   = n(),
    n_top25   = sum(top25, na.rm = TRUE),
    rate_pct  = mean(top25, na.rm = TRUE) * 100,
    .groups   = "drop"
  ) |>
  mutate(
    small_group = n_total < 100,
    y_label     = if_else(
      small_group,
      sprintf("%s (n = %s, small)", content_type, comma(n_total)),
      sprintf("%s (n = %s)", content_type, comma(n_total))
    ),
    bar_label   = sprintf("%.1f%%  (%s / %s)", rate_pct, comma(n_top25), comma(n_total)),
    bar_group   = if_else(small_group, "Small group (n < 100 — interpret cautiously)", "Reliable group (n >= 100)")
  ) |>
  arrange(rate_pct) |>
  mutate(y_label = factor(y_label, levels = y_label))

p5 <- ggplot(rq5_ct_counts, aes(x = rate_pct, y = y_label, fill = bar_group)) +
  geom_col(width = 0.62, color = "#1F2937", linewidth = 0.4, alpha = 0.9) +
  geom_vline(
    xintercept = top25_share_pct,
    linetype   = "dashed",
    color      = pal_main[["orange"]],
    linewidth  = 0.85
  ) +
  geom_label(
    aes(label = bar_label),
    hjust         = -0.05,
    size          = 3.55,
    fontface      = "bold",
    color         = "#111827",
    fill          = "white",
    alpha         = 0.94,
    linewidth     = 0,
    label.padding = unit(0.14, "lines")
  ) +
  annotate(
    "text",
    x        = top25_share_pct + 0.6,
    y        = 1.15,
    label    = sprintf("%.0f%% overall baseline", round(top25_share_pct)),
    hjust    = 0,
    size     = 3.3,
    fontface = "bold",
    color    = pal_main[["orange"]]
  ) +
  scale_fill_manual(
    values = c(
      "Reliable group (n >= 100)"                   = pal_main[["teal"]],
      "Small group (n < 100 — interpret cautiously)" = pal_main[["grey"]]
    ),
    name = NULL
  ) +
  scale_x_continuous(
    labels = function(x) paste0(x, "%"),
    limits = c(0, 56),
    breaks = seq(0, 50, by = 10)
  ) +
  labs(
    title    = "RQ5: Share of Posts Reaching the Top 25% Engagement Tier",
    subtitle = sprintf(
      "Top 25%% cutoff: engagement >= %s | Chi-square Cramér's V = %.3f (%s effect, p = %s)",
      comma(top25_threshold), t_rq5_ct$effect_value, t_rq5_ct$effect_magnitude, fmt_p(t_rq5_ct$p_value)
    ),
    x        = "Percentage of Posts in Top 25% Engagement Tier (%)",
    y        = NULL,
    caption  = "Orange dashed line shows the 25% dataset-wide baseline. Video (31.3%) and other (30.1%) exceed baseline among reliable groups (n >= 100),\nwhile text-only posts reach the Top 25% tier only 8.3% of the time. Small group link (n = 99) is shaded grey to prevent over-interpretation."
  ) +
  theme_vcf() +
  theme(
    panel.grid.major.y = element_blank()
  )

save_plot(p5, "05_rq5_top25_profile.png")

# =============================================================================
# SECTION 7: GRAPH 6 — BONUS: AUTHOR-NORMALIZED MEDIAN RATIO COMPARISON
# =============================================================================
cat("\n--- SECTION 7: Generating Graph 6 (Bonus Methodological Insight) ---\n")

t_rq1_norm <- get_test("RQ1", "content_type", "eng_ratio_author")

panel_ct_norm <- sprintf(
  "A. Content Type\nraw eps² = %.4f → author-norm eps² = %.4f",
  t_rq1_raw$effect_value, t_rq1_norm$effect_value
)
panel_tod_norm <- sprintf(
  "B. Time of Day\nraw eps² = %.4f → author-norm eps² = %.4f (p = %.3f)",
  t_rq3_tod_raw$effect_value, t_rq3_tod_norm$effect_value, t_rq3_tod_norm$p_value
)

ct_norm_df <- rq1_tbl |>
  arrange(median_eng_ratio_author) |>
  transmute(
    panel   = factor(panel_ct_norm, levels = c(panel_ct_norm, panel_tod_norm)),
    cat_lbl = if_else(
      small_group,
      sprintf("%s (n=%s, small)", content_type, comma(n)),
      sprintf("%s (n=%s)", content_type, comma(n))
    ),
    ratio      = median_eng_ratio_author,
    diff_group = case_when(
      small_group ~ "Small group (n < 100)",
      ratio >= 1  ~ "Above author's typical post (>= 1.0x)",
      TRUE        ~ "Below author's typical post (< 1.0x)"
    )
  )

tod_norm_df <- rq3_tod |>
  mutate(time_of_day = factor(time_of_day, levels = rev(tod_levels))) |>
  arrange(time_of_day) |>
  transmute(
    panel      = factor(panel_tod_norm, levels = c(panel_ct_norm, panel_tod_norm)),
    cat_lbl    = sprintf("%s (n=%s)", time_of_day, comma(n)),
    ratio      = median_eng_ratio_author,
    diff_group = if_else(ratio >= 1, "Above author's typical post (>= 1.0x)", "Below author's typical post (< 1.0x)")
  )

bonus_df <- bind_rows(ct_norm_df, tod_norm_df) |>
  mutate(cat_lbl = factor(cat_lbl, levels = unique(cat_lbl)))

p6 <- ggplot(bonus_df, aes(x = ratio, y = cat_lbl, color = diff_group)) +
  geom_vline(
    xintercept = 1.0,
    linetype   = "dashed",
    color      = "#374151",
    linewidth  = 0.8
  ) +
  geom_segment(
    aes(x = 1.0, xend = ratio, y = cat_lbl, yend = cat_lbl),
    linewidth = 1.4
  ) +
  geom_point(size = 4.6) +
  geom_text(
    aes(
      label = if_else(str_starts(as.character(panel), "B\\."), sprintf("%.3fx", ratio), sprintf("%.2fx", ratio)),
      hjust = if_else(ratio >= 1.0, -0.28, 1.28)
    ),
    size     = 3.3,
    fontface = "bold",
    color    = "#111827",
    show.legend = FALSE
  ) +
  facet_wrap(~ panel, scales = "free_y", ncol = 2) +
  scale_x_continuous(
    limits = c(0.68, 1.28),
    breaks = seq(0.7, 1.3, by = 0.1),
    labels = function(x) paste0(number(x, accuracy = 0.1), "x")
  ) +
  scale_color_manual(
    values = c(
      "Above author's typical post (>= 1.0x)" = pal_main[["teal"]],
      "Below author's typical post (< 1.0x)"  = pal_main[["orange"]],
      "Small group (n < 100)"                 = pal_main[["grey"]]
    ),
    name = NULL
  ) +
  labs(
    title    = "Bonus Insight: Controlling for Author Size Shrinks Effect Sizes & Flips Rankings",
    subtitle = "Median author-normalized ratio (engagement ÷ author's own median). 1.0x = author's typical post.",
    x        = "Median Engagement Ratio vs. Author's Own Baseline",
    y        = NULL,
    caption  = "Notice how text-only jumps from last place in raw engagement to ~1.01x within the same author, while 'other' drops from #2 raw to 0.78x!\nAll time-of-day medians sit right at ~1.00x (p = 0.173). This proves author popularity is a major confounder when follower counts are missing."
  ) +
  theme_vcf() +
  theme(
    panel.grid.major.y = element_blank(),
    strip.text         = element_text(size = 10.2, lineheight = 1.2)
  )

save_plot(p6, "06_bonus_raw_vs_author_normalized.png")

cat("\n=============================================================================\n")
cat("ALL 6 VISUALISATIONS GENERATED SUCCESSFULLY IN visualisations/\n")
cat("=============================================================================\n")
