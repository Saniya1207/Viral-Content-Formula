# ==============================================================================
# English Export Script (Aniket Dubey - 722)
# Creates a 100% English cleaned CSV (0 Cyrillic characters).
# Original raw CSVs and data/vk_posts_cleaned.csv are kept untouched.
# ==============================================================================

library(tidyverse)

# 1. Load cleaned CSV and the English hashtag translation table
df   <- read_csv("data/vk_posts_cleaned.csv", show_col_types = FALSE, locale = locale(encoding = "UTF-8"))
hmap <- read_csv("findings/hashtag_mapping_en.csv", show_col_types = FALSE, locale = locale(encoding = "UTF-8"))

# 2. Replace Russian hashtags with English ("Нет" -> "None", etc.)
df_en <- df |>
  left_join(hmap, by = c("hashtags" = "hashtags_raw")) |>
  mutate(has_text = !is.na(text)) |>
  select(
    post_id, post_link, has_text, text_length,
    date_time, year, hour, weekday, time_of_day,
    author_id, likes, comments, reposts, engagement, top25,
    hashtags = hashtags_en, hashtag_count, has_hashtag,
    content_type_raw, content_type
  )

# 3. Verify that ZERO Russian (Cyrillic) characters remain
cyr_total <- sum(sapply(df_en, function(col) {
  sum(str_detect(replace_na(as.character(col), ""), "[\\p{Cyrillic}]"))
}))

cat("Rows:", nrow(df_en), "| Columns:", ncol(df_en), "\n")
cat("Total Cyrillic characters remaining:", cyr_total, "\n")

if (cyr_total > 0) stop("Cyrillic characters still found!")

# 4. Save the 100% English dataset
write_csv(df_en, "data/vk_posts_cleaned_english.csv")
cat("Saved data/vk_posts_cleaned_english.csv successfully!\n")
