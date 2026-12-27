# ==============================================================================
# Stage 4: Simple Visualisations (Sainath Gadakh - 724)
# Uses ONLY tidyverse (ggplot2) + scales. 6 PNGs (300 dpi, 16:9).
# ==============================================================================

library(tidyverse)
library(scales)
dir.create("visualisations", showWarnings = FALSE)

# 1. Load 100% English dataset + author-normalized ratio
df <- read_csv("data/vk_posts_cleaned_english.csv", show_col_types = FALSE) |>
  mutate(
    time_of_day = factor(time_of_day, levels = c("Morning", "Afternoon", "Evening", "Night")),
    weekday     = factor(weekday, levels = c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"))
  )

author_med <- df |>
  group_by(author_id) |>
  summarise(author_median_eng = median(engagement), .groups = "drop")

df <- df |>
  left_join(author_med, by = "author_id") |>
  mutate(eng_ratio_author = engagement / author_median_eng)

overall_med <- median(df$engagement)

# ------------------------------------------------------------------------------
# Graph 1 (RQ1): Content Type vs Engagement (log10 boxplot)
# ------------------------------------------------------------------------------
rq1 <- read_csv("findings/tables/rq1_content_type_summary.csv", show_col_types = FALSE)

p1 <- df |>
  left_join(rq1 |> select(content_type, n, median_eng, small_group), by = "content_type") |>
  mutate(label = paste0(content_type, "\n(n=", comma(n), ifelse(small_group, ", small)", ")"))) |>
  ggplot(aes(x = reorder(label, median_eng), y = engagement, fill = small_group)) +
  geom_boxplot(outlier.alpha = 0.08, width = 0.6) +
  geom_hline(yintercept = overall_med, linetype = "dashed", color = "#D55E00") +
  scale_y_log10(labels = comma) +
  scale_fill_manual(values = c("FALSE" = "#0072B2", "TRUE" = "#9CA3AF"),
                    labels = c("Reliable (n >= 100)", "Small group (n < 100)"), name = NULL) +
  labs(
    title    = "RQ1: Engagement by Content Type (Log Scale)",
    subtitle = "Ordered by median raw engagement | Dashed line = overall median (2,037)",
    x = NULL, y = "Engagement = Likes + Comments + Reposts (log10)",
    caption  = "Source: VK popular posts (n = 23,453, all >= 501 likes). Small group link (n = 99) is grey."
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top")

ggsave("visualisations/01_rq1_content_type_engagement.png", p1, width = 12, height = 6.75, dpi = 300, bg = "white")

# ------------------------------------------------------------------------------
# Graph 2 (RQ2): Hashtags vs No Hashtags (Raw vs Author-Normalized)
# ------------------------------------------------------------------------------
p2_data <- df |>
  mutate(group = if_else(has_hashtag, "Has Hashtag\n(n = 432, 1.84%)", "No Hashtag\n(n = 23,021, 98.16%)")) |>
  select(group, `A. Raw Engagement` = engagement, `B. Author-Normalized Ratio (1.0 = Author Median)` = eng_ratio_author) |>
  pivot_longer(-group, names_to = "panel", values_to = "value")

p2 <- ggplot(p2_data, aes(x = group, y = value, fill = group)) +
  geom_boxplot(outlier.alpha = 0.08, width = 0.5, show.legend = FALSE) +
  facet_wrap(~panel, scales = "free_y") +
  scale_y_log10(labels = comma) +
  scale_fill_manual(values = c("#009E73", "#0072B2")) +
  labs(
    title    = "RQ2: Do Hashtags Change Engagement?",
    subtitle = "Raw gap disappears after comparing each post with its own author's median (p = 0.242, not significant)",
    x = NULL, y = "Value (log10 scale)",
    caption  = "Source: VK popular posts (n = 23,453). Association is not causation."
  ) +
  theme_minimal(base_size = 12)

ggsave("visualisations/02_rq2_hashtags_engagement.png", p2, width = 12, height = 6.75, dpi = 300, bg = "white")

# ------------------------------------------------------------------------------
# Graph 3 (RQ3): Posting Time (Time of Day & Weekday)
# ------------------------------------------------------------------------------
rq3_tod <- read_csv("findings/tables/rq3_time_of_day_summary.csv", show_col_types = FALSE) |>
  mutate(panel = "A. Time of Day", label = as.character(time_of_day))
rq3_day <- read_csv("findings/tables/rq3_weekday_summary.csv", show_col_types = FALSE) |>
  mutate(panel = "B. Weekday", label = as.character(weekday))

p3_data <- bind_rows(rq3_tod |> select(panel, label, n, median_eng),
                     rq3_day |> select(panel, label, n, median_eng)) |>
  mutate(label = factor(label, levels = c("Morning","Afternoon","Evening","Night","Mon","Tue","Wed","Thu","Fri","Sat","Sun")))

p3 <- ggplot(p3_data, aes(x = label, y = median_eng, fill = panel)) +
  geom_col(width = 0.65, show.legend = FALSE) +
  geom_text(aes(label = paste0(comma(round(median_eng)), "\n(n=", comma(n), ")")), vjust = -0.3, size = 3.2) +
  geom_hline(yintercept = overall_med, linetype = "dashed", color = "#D55E00") +
  facet_wrap(~panel, scales = "free_x") +
  scale_y_continuous(labels = comma, expand = expansion(mult = c(0, 0.18))) +
  scale_fill_manual(values = c("#0072B2", "#009E73")) +
  labs(
    title    = "RQ3: Median Raw Engagement by Posting Time",
    subtitle = "Original timezone is UNVERIFIED | Differences disappear after author-normalization (p > 0.12)",
    x = NULL, y = "Median Raw Engagement",
    caption  = "Dashed line = overall median (2,037). Source: VK popular posts (n = 23,453)."
  ) +
  theme_minimal(base_size = 12)

ggsave("visualisations/03_rq3_posting_time.png", p3, width = 12, height = 6.75, dpi = 300, bg = "white")

# ------------------------------------------------------------------------------
# Graph 4 (RQ4): Content Type x Time of Day Heatmap
# ------------------------------------------------------------------------------
rq4 <- read_csv("findings/tables/rq4_combo_summary.csv", show_col_types = FALSE) |>
  mutate(
    time_of_day = factor(time_of_day, levels = c("Morning","Afternoon","Evening","Night")),
    fill_val = if_else(reliable_group, median_eng, NA_real_),
    tile_txt = if_else(reliable_group,
                       paste0(comma(round(median_eng)), "\n(n=", comma(n), ")"),
                       paste0("small\n(n=", n, ")"))
  )

p4 <- ggplot(rq4, aes(x = time_of_day, y = content_type, fill = fill_val)) +
  geom_tile(color = "white", linewidth = 1) +
  geom_text(aes(label = tile_txt), size = 3.6, color = "#111827") +
  scale_fill_gradient(low = "#DBEAFE", high = "#1D4ED8", na.value = "#E5E7EB",
                      name = "Median\nEngagement", labels = comma) +
  labs(
    title    = "RQ4: Content Type x Time of Day Heatmap",
    subtitle = "Grey tiles have n < 100 (too small to declare winners) | Timezone unverified",
    x = "Time of Day", y = "Content Type",
    caption  = "Source: VK popular posts (n = 23,453). Reliable top combo: video x Afternoon (2,466)."
  ) +
  theme_minimal(base_size = 12)

ggsave("visualisations/04_rq4_content_time_heatmap.png", p4, width = 12, height = 6.75, dpi = 300, bg = "white")

# ------------------------------------------------------------------------------
# Graph 5 (RQ5): % of Posts Reaching Top 25% Tier by Content Type
# ------------------------------------------------------------------------------
rq5 <- read_csv("findings/tables/rq5_top25_content_type.csv", show_col_types = FALSE) |>
  mutate(small_group = n_total < 100)

p5 <- ggplot(rq5, aes(x = top25_rate_pct, y = reorder(content_type, top25_rate_pct), fill = small_group)) +
  geom_col(width = 0.65) +
  geom_vline(xintercept = 25, linetype = "dashed", color = "#D55E00", linewidth = 0.9) +
  geom_label(aes(label = paste0(top25_rate_pct, "% (", comma(n_top25), "/", comma(n_total), ")")),
             hjust = -0.05, size = 3.4, fill = "white", linewidth = 0) +
  scale_x_continuous(limits = c(0, 56), labels = function(x) paste0(x, "%")) +
  scale_fill_manual(values = c("FALSE" = "#0072B2", "TRUE" = "#9CA3AF"),
                    labels = c("Reliable (n >= 100)", "Small group (n < 100)"), name = NULL) +
  labs(
    title    = "RQ5: Share of Posts Reaching Top 25% (Engagement >= 4,146)",
    subtitle = "Orange dashed line = 25% overall average | Video leads reliable groups (31.32%)",
    x = "% of Posts in Top 25%", y = NULL,
    caption  = "Non-circular feature only. Small group link (n = 99) is grey. Source: VK popular posts."
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top")

ggsave("visualisations/05_rq5_top25_profile.png", p5, width = 12, height = 6.75, dpi = 300, bg = "white")

# ------------------------------------------------------------------------------
# Graph 6 (Bonus): Author-Normalized Median Ratios (1.0x = Author's Typical Post)
# ------------------------------------------------------------------------------
p6_ct <- rq1 |>
  transmute(panel = "A. Content Type", label = content_type, ratio = median_eng_ratio_author, small = small_group)
p6_tod <- rq3_tod |>
  transmute(panel = "B. Time of Day", label = as.character(time_of_day), ratio = median_eng_ratio_author, small = FALSE)

p6_data <- bind_rows(p6_ct, p6_tod)

p6 <- ggplot(p6_data, aes(x = ratio, y = reorder(label, ratio), color = ratio >= 1)) +
  geom_vline(xintercept = 1, linetype = "dashed", color = "#374151") +
  geom_segment(aes(x = 1, xend = ratio, y = label, yend = label), linewidth = 1.2) +
  geom_point(size = 4) +
  geom_text(aes(label = sprintf("%.3fx", ratio)), hjust = ifelse(p6_data$ratio >= 1, -0.35, 1.35), size = 3.3, show.legend = FALSE) +
  facet_wrap(~panel, scales = "free_y") +
  scale_x_continuous(limits = c(0.68, 1.28), labels = function(x) paste0(x, "x")) +
  scale_color_manual(values = c("TRUE" = "#009E73", "FALSE" = "#D55E00"),
                     labels = c("Below author median (< 1.0x)", "At/above author median (>= 1.0x)"), name = NULL) +
  labs(
    title    = "Bonus: Author-Normalized Median Ratio (1.0x = Same Author's Typical Post)",
    subtitle = "After controlling for author baseline, 'other' flips to lowest (0.775x) and time differences vanish",
    x = "Median (Post Engagement / Author Median Engagement)", y = NULL,
    caption  = "Source: VK popular posts (n = 23,453, 90 authors). link (n = 99) is a small group."
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top")

ggsave("visualisations/06_bonus_raw_vs_author_normalized.png", p6, width = 12, height = 6.75, dpi = 300, bg = "white")

cat("Saved all 6 PNG charts to visualisations/\n")
