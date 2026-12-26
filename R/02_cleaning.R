# ==============================================================================
# Project: The Viral Content Formula (VK Social Media Posts Analysis)
# Script:  R/02_cleaning.R
# Stage:   2 of 5 — Data Loading, Quality Checks & Cleaning
# Author:  Aniket (Data Collection & Quality Specialist)
# Purpose: Verify raw CSV files, check data quality, translate Russian labels,
#          group content types, engineer analysis features, and save a clean
#          analysis-ready dataset with full transparency logs.
# Usage:   Run from the project root folder (Viral-Content-Formula/)
# ==============================================================================


# ------------------------------------------------------------------------------
# SECTION 1: Load Packages & Ensure Required Folders Exist
# ------------------------------------------------------------------------------
# tidyverse gives us readr, dplyr, tidyr, stringr, lubridate, and ggplot2.
library(tidyverse)

# Create output folders if they do not already exist (no error if they do).
dir.create("data", showWarnings = FALSE)
dir.create("findings", showWarnings = FALSE)

cat("============================================================\n")
cat("STAGE 2: VK DATASET CLEANING & QUALITY CHECKS\n")
cat("============================================================\n\n")


# ------------------------------------------------------------------------------
# SECTION 2: Verify Raw Files (MD5 Check) & Load Raw Dataset
# ------------------------------------------------------------------------------
# There are two CSV files inside data/. We compute their MD5 fingerprints
# to check whether they are exact byte-for-byte duplicates.
file_main <- "data/vk_social_posts_dataset.csv"
file_meta <- "data/vk_filtered_posts_metadata.csv"

md5_values <- tools::md5sum(c(file_main, file_meta))
print(md5_values)

if (unname(md5_values[1]) == unname(md5_values[2])) {
  cat("MD5 CHECK: Both CSV files are IDENTICAL. Using vk_social_posts_dataset.csv.\n\n")
} else {
  cat("MD5 CHECK: Files are DIFFERENT! Please inspect manually before proceeding.\n\n")
}

# Load the raw dataset with explicit UTF-8 encoding so Russian text displays properly.
vk_raw <- readr::read_csv(
  file_main,
  locale = readr::locale(encoding = "UTF-8"),
  show_col_types = FALSE
)

# Print basic structure and verification checks.
cat("--- Raw Dataset Overview ---\n")
cat("Rows:", nrow(vk_raw), "| Columns:", ncol(vk_raw), "\n")
cat("Column names:\n")
print(names(vk_raw))
cat("\nData types:\n")
glimpse(vk_raw)

cat("\n--- Key Range & Uniqueness Checks ---\n")
cat("Likes     -> Min:", min(vk_raw$Likes, na.rm = TRUE),
    "| Max:", max(vk_raw$Likes, na.rm = TRUE), "\n")
cat("Comments  -> Min:", min(vk_raw$Comments, na.rm = TRUE),
    "| Max:", max(vk_raw$Comments, na.rm = TRUE), "\n")
cat("Reposts   -> Min:", min(vk_raw$Reposts, na.rm = TRUE),
    "| Max:", max(vk_raw$Reposts, na.rm = TRUE), "\n")
cat("Note: Minimum Likes >= 501 confirms popular-posts selection bias.\n")

cat("Unique Author IDs :", dplyr::n_distinct(vk_raw$`Author ID`), "\n")
cat("Unique Post IDs   :", dplyr::n_distinct(vk_raw$`Post ID`), "\n")
cat("Unique Post Links :", dplyr::n_distinct(vk_raw$`Post Link`), "\n")
cat("Raw Date Range    :",
    as.character(min(vk_raw$`Date & Time`, na.rm = TRUE)), "to",
    as.character(max(vk_raw$`Date & Time`, na.rm = TRUE)), "\n\n")

# Start a transparent cleaning log to track row counts at every stage.
cleaning_log <- tibble(
  step = character(),
  rows_before = integer(),
  rows_after = integer(),
  rows_removed = integer(),
  reason = character()
)

# Helper function to add a row to our cleaning_log table.
add_log <- function(log_tbl, step_name, before, after, reason_text) {
  dplyr::bind_rows(
    log_tbl,
    tibble(
      step = step_name,
      rows_before = as.integer(before),
      rows_after = as.integer(after),
      rows_removed = as.integer(before - after),
      reason = reason_text
    )
  )
}

cleaning_log <- add_log(
  cleaning_log,
  "1. Load raw CSV (vk_social_posts_dataset.csv)",
  nrow(vk_raw),
  nrow(vk_raw),
  "Initial load with UTF-8 encoding; verified identical to vk_filtered_posts_metadata.csv via MD5."
)


# ------------------------------------------------------------------------------
# SECTION 3: Data Quality Checks (Missing Values, Duplicates, Post ID Repeats)
# ------------------------------------------------------------------------------
cat("--- Missing Values Check (NA, empty string, whitespace-only) ---\n")
missing_summary <- purrr::map_dfr(names(vk_raw), function(col_name) {
  x <- vk_raw[[col_name]]
  n_na <- sum(is.na(x))
  n_empty <- if (is.character(x)) sum(!is.na(x) & x == "") else 0L
  n_ws <- if (is.character(x)) sum(!is.na(x) & x != "" & trimws(x) == "") else 0L
  tibble(
    column = col_name,
    n_na = n_na,
    n_empty = n_empty,
    n_whitespace_only = n_ws
  )
})
print(missing_summary)
cat("Note: Missing Text values (media-only posts with no caption) are VALID and kept.\n\n")

# Check exact duplicate rows and duplicate Post Links.
n_exact_dups <- sum(duplicated(vk_raw))
n_dup_links <- sum(duplicated(vk_raw$`Post Link`))
n_dup_post_ids <- sum(duplicated(vk_raw$`Post ID`))

cat("--- Duplicate Checks ---\n")
cat("Exact duplicate rows   :", n_exact_dups, "\n")
cat("Duplicate Post Links   :", n_dup_links, "\n")
cat("Duplicate Post IDs     :", n_dup_post_ids, "\n")

# Inspect repeated Post IDs to verify why Post Link must be the unique ID.
repeated_post_ids <- vk_raw |>
  dplyr::group_by(`Post ID`) |>
  dplyr::summarise(
    n_rows = dplyr::n(),
    n_authors = dplyr::n_distinct(`Author ID`),
    n_links = dplyr::n_distinct(`Post Link`),
    .groups = "drop"
  ) |>
  dplyr::filter(n_rows > 1)

cat("Post IDs appearing in more than 1 row:", nrow(repeated_post_ids), "\n")
cat("All repeated Post IDs belong to DIFFERENT authors:",
    all(repeated_post_ids$n_authors > 1), "\n")
cat("Conclusion: Use 'post_link' as the unique post identifier, NOT 'post_id'.\n\n")

# Work on a copy so vk_raw stays untouched in memory.
vk_clean <- vk_raw

# Remove exact duplicate rows ONLY if any exist.
rows_before_dup <- nrow(vk_clean)
if (n_exact_dups > 0) {
  vk_clean <- dplyr::distinct(vk_clean)
}
cleaning_log <- add_log(
  cleaning_log,
  "2. Check exact duplicate rows",
  rows_before_dup,
  nrow(vk_clean),
  if (n_exact_dups == 0) "No exact duplicate rows found; 0 rows removed."
  else paste("Removed", n_exact_dups, "exact duplicate rows.")
)

# Remove duplicate Post Links ONLY if any exist (keeping first occurrence).
rows_before_link <- nrow(vk_clean)
n_link_dups_now <- sum(duplicated(vk_clean$`Post Link`))
if (n_link_dups_now > 0) {
  vk_clean <- dplyr::distinct(vk_clean, `Post Link`, .keep_all = TRUE)
}
cleaning_log <- add_log(
  cleaning_log,
  "3. Check duplicate Post Links",
  rows_before_link,
  nrow(vk_clean),
  if (n_link_dups_now == 0) "No duplicate Post Links found; all 23,453 posts are unique."
  else paste("Removed", n_link_dups_now, "duplicate Post Link rows.")
)


# ------------------------------------------------------------------------------
# SECTION 4: Parse Date & Time and Create Calendar/Time Features
# ------------------------------------------------------------------------------
# IMPORTANT LIMITATION:
# We pass tz = "UTC" ONLY as a technical container to parse the timestamp string
# cleanly in R without shifting values based on the user's laptop timezone.
# The ORIGINAL timezone of the VK dataset is UNVERIFIED!
cat("--- Date & Time Parsing ---\n")
cat("WARNING: Using tz = 'UTC' ONLY as a technical parsing container.\n")
cat("         The original timezone of timestamps in the dataset is UNVERIFIED.\n")

vk_clean <- vk_clean |>
  dplyr::mutate(
    date_time = as.POSIXct(`Date & Time`, tz = "UTC"),
    year = as.integer(lubridate::year(date_time)),
    hour = as.integer(lubridate::hour(date_time)),
    weekday = lubridate::wday(
      date_time,
      label = TRUE,
      abbr = TRUE,
      week_start = 1
    ) |>
      # Ensure plain ordered factor with clean English labels Mon..Sun
      factor(
        levels = c("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"),
        ordered = TRUE
      )
  )

# Confirm zero failed timestamp parses and print final date range.
stopifnot(sum(is.na(vk_clean$date_time)) == 0)
stopifnot(sum(is.na(vk_clean$weekday)) == 0)

cat("Parsed date_time NA count:", sum(is.na(vk_clean$date_time)), "\n")
cat("Exact parsed date range  :",
    format(min(vk_clean$date_time), "%Y-%m-%d %H:%M:%S"), "to",
    format(max(vk_clean$date_time), "%Y-%m-%d %H:%M:%S"), "(tz unverified)\n")
cat("Years covered:\n")
print(dplyr::count(vk_clean, year))
cat("\n")


# ------------------------------------------------------------------------------
# SECTION 5: Translate Russian 'Time of Day' Labels to English
# ------------------------------------------------------------------------------
# The raw dataset stores Time of Day in Russian:
#   Утро  = Morning
#   День  = Afternoon
#   Вечер = Evening
#   Ночь  = Night
# We use Unicode escapes inside case_when so the script works on any OS locale
# and with all dplyr versions (no deprecation warning).
vk_clean <- vk_clean |>
  dplyr::mutate(
    time_of_day = dplyr::case_when(
      `Time of Day` == "\u0423\u0442\u0440\u043e"  ~ "Morning",    # Утро
      `Time of Day` == "\u0414\u0435\u043d\u044c"  ~ "Afternoon",  # День
      `Time of Day` == "\u0412\u0435\u0447\u0435\u0440" ~ "Evening", # Вечер
      `Time of Day` == "\u041d\u043e\u0447\u044c"  ~ "Night",      # Ночь
      TRUE ~ NA_character_
    ) |>
      factor(levels = c("Morning", "Afternoon", "Evening", "Night"), ordered = TRUE)
  )

# Check that every row mapped cleanly with no unexpected or missing labels.
stopifnot(sum(is.na(vk_clean$time_of_day)) == 0)
cat("--- Translated Time of Day Counts ---\n")
print(dplyr::count(vk_clean, `Time of Day`, time_of_day))
cat("\n")


# ------------------------------------------------------------------------------
# SECTION 6: Group All 42 Raw Content Types into 6 Clean Categories
# ------------------------------------------------------------------------------
# First, we check how many unique raw values exist in the data.
# Mapping rules (checked in order from top to bottom):
#   1. Contains BOTH 'photo' AND 'video' -> "mixed photo+video"
#   2. Contains 'photo' (without video)  -> "photo"
#   3. Contains 'video' (without photo)  -> "video"
#   4. Contains 'link' attachment/text_with_link (no photo/video) -> "link"
#   5. Exact 'text_only'                 -> "text only"
#   6. Everything else (empty, poll, doc, audio, page) -> "other"
vk_clean <- vk_clean |>
  dplyr::mutate(
    content_type = dplyr::case_when(
      stringr::str_detect(`Content Type`, "photo") &
        stringr::str_detect(`Content Type`, "video") ~ "mixed photo+video",
      stringr::str_detect(`Content Type`, "photo") ~ "photo",
      stringr::str_detect(`Content Type`, "video") ~ "video",
      stringr::str_detect(`Content Type`, "link") ~ "link",
      `Content Type` == "text_only" ~ "text only",
      TRUE ~ "other"
    )
  )

# Create and save the complete raw -> grouped mapping table for transparency.
content_type_mapping <- vk_clean |>
  dplyr::count(`Content Type`, content_type, name = "n_posts") |>
  dplyr::rename(
    raw_content_type = `Content Type`,
    grouped_content_type = content_type
  ) |>
  dplyr::arrange(grouped_content_type, dplyr::desc(n_posts))

readr::write_csv(content_type_mapping, "findings/content_type_mapping.csv")

# Verify exact 6 categories and zero NAs.
expected_types <- c("photo", "video", "mixed photo+video", "link", "text only", "other")
stopifnot(sum(is.na(vk_clean$content_type)) == 0)
stopifnot(setequal(unique(vk_clean$content_type), expected_types))

cat("--- Content Type Grouping Summary ---\n")
cat("Total unique raw Content Type values:", nrow(content_type_mapping), "\n")
print(dplyr::count(vk_clean, content_type, sort = TRUE))
cat("Saved full mapping table to: findings/content_type_mapping.csv\n\n")


# ------------------------------------------------------------------------------
# SECTION 7: Feature Engineering (Hashtags, Total Engagement, Top 25% Flag)
# ------------------------------------------------------------------------------
# In the raw data, "Нет" (Russian for "No") means the post has 0 hashtags.
# For all 432 non-"Нет" posts, every hashtag starts with "#".
# Therefore, counting "#" symbols gives the exact number of hashtags per post.
vk_clean <- vk_clean |>
  dplyr::mutate(
    hashtag_count = dplyr::if_else(
      is.na(Hashtags) | Hashtags == "\u041d\u0435\u0442",
      0L,
      as.integer(stringr::str_count(Hashtags, "#"))
    ),
    has_hashtag = hashtag_count > 0L,
    engagement = Likes + Comments + Reposts
  )

# Define Top 25% performers using the 75th percentile (Q3) of engagement.
q3_threshold <- as.numeric(stats::quantile(vk_clean$engagement, probs = 0.75, na.rm = TRUE))

vk_clean <- vk_clean |>
  dplyr::mutate(
    top25 = engagement >= q3_threshold
  )

cat("--- Feature Engineering Summary ---\n")
cat("Posts with hashtags (TRUE) :", sum(vk_clean$has_hashtag),
    sprintf("(%.2f%%)", 100 * mean(vk_clean$has_hashtag)), "\n")
cat("Posts without hashtags     :", sum(!vk_clean$has_hashtag),
    sprintf("(%.2f%%)", 100 * mean(!vk_clean$has_hashtag)), "\n")
cat("Hashtag count distribution:\n")
print(dplyr::count(vk_clean, hashtag_count))

cat("\nEngagement (Likes + Comments + Reposts):\n")
cat("  Min    :", min(vk_clean$engagement), "\n")
cat("  Q1     :", as.numeric(stats::quantile(vk_clean$engagement, 0.25)), "\n")
cat("  Median :", stats::median(vk_clean$engagement), "\n")
cat("  Q3     :", q3_threshold, " (Top 25% threshold)\n")
cat("  Max    :", max(vk_clean$engagement), "\n")
cat("  Top 25% posts count (engagement >= Q3):", sum(vk_clean$top25),
    sprintf("(%.2f%%)", 100 * mean(vk_clean$top25)), "\n\n")


# ------------------------------------------------------------------------------
# SECTION 8: Finalise Column Names & Save Cleaning Log
# ------------------------------------------------------------------------------
# Rename raw columns into clean, consistent snake_case names for easy coding.
vk_final <- vk_clean |>
  dplyr::transmute(
    post_id          = as.character(`Post ID`),
    post_link        = `Post Link`,
    text             = Text,
    date_time        = date_time,
    author_id        = as.character(`Author ID`),
    likes            = as.integer(Likes),
    comments         = as.integer(Comments),
    reposts          = as.integer(Reposts),
    hashtags         = Hashtags,
    content_type_raw = `Content Type`,
    text_length      = as.integer(`Text Length`),
    time_of_day_raw  = `Time of Day`,
    year             = year,
    hour             = hour,
    weekday          = weekday,
    time_of_day      = time_of_day,
    content_type     = content_type,
    hashtag_count    = hashtag_count,
    has_hashtag      = has_hashtag,
    engagement       = as.integer(engagement),
    top25            = top25
  )

# Log the final step (no rows dropped during cleaning/feature engineering).
cleaning_log <- add_log(
  cleaning_log,
  "4. Final cleaned & feature-engineered dataset",
  nrow(vk_clean),
  nrow(vk_final),
  "Parsed timestamps, translated Time of Day, grouped 42 content types into 6 categories, added hashtag/engagement/top25 features. Kept 6,906 NA Text rows (valid media-only posts)."
)

# Save the transparent cleaning log.
readr::write_csv(cleaning_log, "findings/cleaning_log.csv")
cat("--- Cleaning Log ---\n")
print(cleaning_log)
cat("Saved cleaning log to: findings/cleaning_log.csv\n\n")


# ------------------------------------------------------------------------------
# SECTION 9: Save Cleaned Dataset & Print Final Summary
# ------------------------------------------------------------------------------
output_path <- "data/vk_posts_cleaned.csv"
readr::write_csv(vk_final, output_path)

cat("============================================================\n")
cat("FINAL SUMMARY — CLEANED DATASET SAVED\n")
cat("============================================================\n")
cat("Output file :", output_path, "\n")
cat("Rows        :", nrow(vk_final), "\n")
cat("Columns     :", ncol(vk_final), "\n")
cat("Column names:\n")
print(names(vk_final))
cat("\nREMINDER: Kaggle dataset licence is 'Unknown'.\n")
cat("          Do NOT upload raw or cleaned CSV files to GitHub!\n")
cat("============================================================\n")
