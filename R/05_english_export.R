# ==============================================================================
# Stage 5 Helper: Export 100% English-Only Cleaned CSV
# Creates data/vk_posts_cleaned_english.csv with ZERO Cyrillic characters
# (keeps original raw CSVs untouched for reproducibility).
#
# HOW IT WORKS:
#   1. Reads data/vk_posts_cleaned.csv (23,453 rows x 21 cols)
#   2. Reads findings/hashtag_mapping_en.csv (maps "Нет" -> "None" and all 114
#      Russian/mixed hashtags to readable English equivalents)
#   3. Drops raw Russian columns (`time_of_day_raw`, raw Russian `text`) and
#      adds `has_text` (TRUE/FALSE) alongside `text_length`
#   4. Verifies ZERO Cyrillic characters remain in ANY column
#   5. Saves data/vk_posts_cleaned_english.csv
# ==============================================================================

suppressPackageStartupMessages(library(tidyverse))

cat("============================================================\n")
cat("EXPORTING 100% ENGLISH-ONLY CLEANED CSV\n")
cat("============================================================\n\n")

cleaned_path <- "data/vk_posts_cleaned.csv"
map_path     <- "findings/hashtag_mapping_en.csv"
out_path     <- "data/vk_posts_cleaned_english.csv"

if (!file.exists(cleaned_path)) stop("Missing ", cleaned_path, ". Run R/02_cleaning.R first.")
if (!file.exists(map_path))     stop("Missing ", map_path, ".")

df <- read_csv(cleaned_path, show_col_types = FALSE, locale = locale(encoding = "UTF-8"))
hmap <- read_csv(map_path, show_col_types = FALSE, locale = locale(encoding = "UTF-8"))

# Join English hashtag mapping and verify no unmapped values
df_en <- df |>
  left_join(hmap, by = c("hashtags" = "hashtags_raw"))

unmapped <- df_en |> filter(is.na(hashtags_en)) |> distinct(hashtags)
if (nrow(unmapped) > 0) {
  print(unmapped)
  stop("Found unmapped hashtag values above!")
}

# Build clean, 100% English dataset (keeps all analysis features)
df_en <- df_en |>
  mutate(
    has_text = !is.na(text)
  ) |>
  select(
    post_id,
    post_link,
    has_text,
    text_length,
    date_time,
    year,
    hour,
    weekday,
    time_of_day,
    author_id,
    likes,
    comments,
    reposts,
    engagement,
    top25,
    hashtags_en,
    hashtag_count,
    has_hashtag,
    content_type_raw,
    content_type
  ) |>
  rename(hashtags = hashtags_en)

# Strict verification: ZERO Cyrillic characters anywhere in df_en
cyr_counts <- map_int(df_en, ~sum(str_detect(replace_na(as.character(.x), ""), "[\\p{Cyrillic}]")))
total_cyr <- sum(cyr_counts)

cat("Rows:", nrow(df_en), "| Columns:", ncol(df_en), "\n")
cat("Total Cyrillic characters remaining across all columns:", total_cyr, "\n")

if (total_cyr > 0) {
  print(cyr_counts[cyr_counts > 0])
  stop("Cyrillic characters still detected!")
}

write_csv(df_en, out_path)
cat("Saved 100% English CSV to:", out_path, "\n")
cat("Note: Original raw CSVs and data/vk_posts_cleaned.csv were kept untouched.\n")
