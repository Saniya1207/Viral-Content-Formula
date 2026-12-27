# ==============================================================================
# Stage 2: Data Cleaning & Quality Check (Aniket Dubey - 722)
# Simple beginner-friendly R script using tidyverse.
# Run from the project root folder: Viral-Content-Formula/
# ==============================================================================

library(tidyverse)

# Create output folders if they do not exist
dir.create("data", showWarnings = FALSE)
dir.create("findings", showWarnings = FALSE)

# 1. Check if both CSV files in data/ are identical
file1 <- "data/vk_social_posts_dataset.csv"
file2 <- "data/vk_filtered_posts_metadata.csv"

if (file.exists(file2)) {
  hashes <- tools::md5sum(c(file1, file2))
  cat("MD5 File 1:", hashes[1], "\n")
  cat("MD5 File 2:", hashes[2], "\n")
  cat("Are both files identical?", unname(hashes[1] == hashes[2]), "\n\n")
}

# 2. Load the raw dataset (UTF-8 so Russian text loads properly)
raw <- read_csv(file1, show_col_types = FALSE, locale = locale(encoding = "UTF-8"))
cat("Raw rows:", nrow(raw), "| Raw columns:", ncol(raw), "\n")
cat("Likes min:", min(raw$Likes), "| max:", max(raw$Likes), "\n")
cat("Unique Authors:", n_distinct(raw$`Author ID`), "\n")
cat("Unique Post IDs:", n_distinct(raw$`Post ID`), "\n")
cat("Unique Post Links:", n_distinct(raw$`Post Link`), "\n\n")

# 3. Check missing values and duplicates
cat("Missing (NA) values per column:\n")
print(colSums(is.na(raw)))
# Note: 6,906 missing Text values are valid photo/video posts with no caption.

exact_dupes <- sum(duplicated(raw))
link_dupes  <- sum(duplicated(raw$`Post Link`))
cat("\nExact duplicate rows:", exact_dupes, "\n")
cat("Duplicate Post Links:", link_dupes, "\n")

# Log row counts before and after every step
cleaning_log <- tibble(
  step = c(
    "1. Load raw CSV (vk_social_posts_dataset.csv)",
    "2. Check exact duplicate rows",
    "3. Check duplicate Post Links"
  ),
  rows_before  = c(nrow(raw), nrow(raw), nrow(raw)),
  rows_after   = c(nrow(raw), nrow(raw), nrow(raw)),
  rows_removed = c(0L, 0L, 0L),
  reason = c(
    "Initial load (UTF-8); verified identical to vk_filtered_posts_metadata.csv via MD5.",
    "No exact duplicate rows found; 0 rows removed.",
    "No duplicate Post Links found; all 23,453 posts are unique."
  )
)

# 4. Clean dates, translate Time of Day, and group Content Type
# Note: tz = "UTC" is ONLY a technical container; original timezone is UNVERIFIED.
clean <- raw |>
  mutate(
    date_time = as.POSIXct(`Date & Time`, tz = "UTC"),
    year      = year(date_time),
    hour      = hour(date_time),
    weekday   = wday(date_time, label = TRUE, abbr = TRUE, week_start = 1),

    # Translate Russian Time of Day to English
    time_of_day = case_when(
      `Time of Day` == "\u0423\u0442\u0440\u043e" ~ "Morning",    # Утро
      `Time of Day` == "\u0414\u0435\u043d\u044c" ~ "Afternoon",  # День
      `Time of Day` == "\u0412\u0435\u0447\u0435\u0440" ~ "Evening", # Вечер
      `Time of Day` == "\u041d\u043e\u0447\u044c" ~ "Night",      # Ночь
      TRUE ~ NA_character_
    ),

    # Group 42 raw Content Type values into 6 simple categories
    content_type = case_when(
      str_detect(`Content Type`, "photo") & str_detect(`Content Type`, "video") ~ "mixed photo+video",
      str_detect(`Content Type`, "photo") ~ "photo",
      str_detect(`Content Type`, "video") ~ "video",
      str_detect(`Content Type`, "link")  ~ "link",
      `Content Type` == "text_only"       ~ "text only",
      TRUE                                ~ "other"
    ),

    # Create hashtag and engagement features
    # "Нет" means No hashtags in Russian
    hashtag_count = if_else(Hashtags == "\u041d\u0435\u0442", 0L, str_count(Hashtags, "#")),
    has_hashtag   = hashtag_count > 0,
    engagement    = Likes + Comments + Reposts
  )

# Flag the Top 25% most engaging posts (engagement >= 75th percentile / Q3)
q3_cutoff <- quantile(clean$engagement, 0.75, na.rm = TRUE)
clean <- clean |>
  mutate(top25 = engagement >= q3_cutoff)

cat("\nQ3 (Top 25%) engagement cutoff:", q3_cutoff, "\n")
cat("Top 25% post count:", sum(clean$top25), "\n")
cat("Note: Original timestamp timezone is UNVERIFIED.\n")

# 5. Rename columns to clean snake_case
clean <- clean |>
  select(
    post_id          = `Post ID`,
    post_link        = `Post Link`,
    text             = Text,
    date_time,
    author_id        = `Author ID`,
    likes            = Likes,
    comments         = Comments,
    reposts          = Reposts,
    hashtags         = Hashtags,
    content_type_raw = `Content Type`,
    text_length      = `Text Length`,
    time_of_day_raw  = `Time of Day`,
    year, hour, weekday, time_of_day, content_type,
    hashtag_count, has_hashtag, engagement, top25
  )

# 6. Save mapping table, cleaning log, and cleaned CSV
content_mapping <- clean |>
  count(content_type_raw, content_type, name = "n_posts") |>
  rename(raw_content_type = content_type_raw, grouped_content_type = content_type) |>
  arrange(grouped_content_type, desc(n_posts))

cleaning_log <- bind_rows(
  cleaning_log,
  tibble(
    step = "4. Final cleaned & feature-engineered dataset",
    rows_before = nrow(raw),
    rows_after = nrow(clean),
    rows_removed = 0L,
    reason = "Parsed dates, translated Time of Day, grouped 42 content types into 6, added hashtag/engagement/top25 features. Kept 6,906 NA Text rows (valid media-only posts)."
  )
)

write_csv(content_mapping, "findings/content_type_mapping.csv")
write_csv(cleaning_log, "findings/cleaning_log.csv")
write_csv(clean, "data/vk_posts_cleaned.csv")

cat("\nSaved data/vk_posts_cleaned.csv:", nrow(clean), "rows x", ncol(clean), "cols\n")
cat("IMPORTANT: Kaggle dataset licence is Unknown — do NOT upload data/*.csv to GitHub.\n")
