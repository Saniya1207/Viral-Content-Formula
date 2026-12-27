# Member Report — Aniket Dubey (722)

**Role:** Data Collection & Quality Specialist  
**Stage:** 2 of 5 (+ English Export)  
**Project:** *The Viral Content Formula: Analysing Engagement Drivers in High-Performing VK Social Media Posts* (R only)  
**Scripts:** [`R/02_cleaning.R`](../R/02_cleaning.R), [`R/05_english_export.R`](../R/05_english_export.R)  
**Language:** R (`tidyverse`)

---

## 1. What Was Done

The raw Kaggle dataset was audited, verified, cleaned, translated into English, and prepared for downstream analysis in R.

- **MD5 Verification of Both Raw CSVs:**  
  `data/vk_social_posts_dataset.csv` and `data/vk_filtered_posts_metadata.csv` produced the **exact same MD5 hash** (`6ca6b43805f219b21bac3f34df4cb9dc`). `data/vk_social_posts_dataset.csv` was selected as the primary input.
- **Dataset Dimensions:** `23,453` rows × `12` raw columns → `23,453` rows × `21` cleaned columns (`0` rows removed) → **`23,453` rows × `20` English-only columns** (`data/vk_posts_cleaned_english.csv`, **`0` Cyrillic characters**).
- **Engagement Floor Verified:**  
  - `likes`: min **`501`**, max **`454,068`** (confirms the `≥ 501` likes popular-posts filter).
  - `comments`: min **`0`**, max **`98,024`**.
  - `reposts`: min **`0`**, max **`90,190`**.
- **Authors & Unique Identifiers:**  
  - Unique `author_id`: **`90`**
  - Unique `post_id`: **`23,437`** (`16` `post_id`s repeat across *different* authors).
  - Unique `post_link`: **`23,453`** (`0` duplicate links, `0` exact duplicate rows) → **`post_link` is the unique post key**.
- **Date Range:** `2011-11-07 13:42:16` to `2024-12-06 20:20:00` (`tz = "UTC"` used strictly as a technical parsing container — **original timezone is unverified**). **`22,661` posts (`96.6%`)** are from `2024`.
- **Missing Values Audit:**  
  - Only `Text` has **`6,906` `NA` values** (`0` empty strings, `0` whitespace-only strings across all columns).
  - These are **valid media-only posts** (photos/videos without captions) and were **kept**.
- **Time of Day Translation (Russian → English):**  
  - `Утро` → `Morning` (`8,238`)
  - `День` → `Afternoon` (`8,336`)
  - `Вечер` → `Evening` (`4,241`)
  - `Ночь` → `Night` (`2,638`)
- **Content Type Grouping (42 Raw Values → 6 Clean Categories):**  
  - `photo`: **`13,302`** | `video`: **`6,632`** | `mixed photo+video`: **`1,907`** | `text only`: **`1,377`** | `other`: **`136`** | `link`: **`99`**  
  *(Full mapping saved in `findings/content_type_mapping.csv`.)*
- **Feature Engineering:**  
  - `hashtag_count` and `has_hashtag`: `"Нет"` = `0` (`23,021` posts, `98.16%`); `432` posts (`1.84%`) contain hashtags (`1`: `407`, `2`: `20`, `3`: `4`, `4`: `1`).
  - `engagement = likes + comments + reposts`: min `514`, Q1 `1,156`, median **`2,037`**, Q3 **`4,146`**, max `496,615`.
  - `top25 = engagement >= 4146` (Q3 threshold) → **`5,864` posts (`25.00%`)**.
- **100% English-Only Export (`R/05_english_export.R`):**  
  - Mapped `"Нет"` → `"None"` and all **114 unique hashtags** to English (`findings/hashtag_mapping_en.csv`).
  - Dropped raw Russian `time_of_day_raw` and free-form Russian `text` columns while keeping `has_text` (`TRUE`/`FALSE`) and `text_length`.
  - Verified **`0` Cyrillic characters** across all columns of `data/vk_posts_cleaned_english.csv`.

> **⚠️ Licence Warning:** The Kaggle dataset licence is **"Unknown"**. Never upload raw or cleaned CSV files (`data/*.csv`, `data/*.zip`) to GitHub. Keep them excluded via `.gitignore`.

---

## 2. Why It Was Done

1. **Reliable Unique Identifier:** MD5 proved both raw files are identical copies. Checking `post_id` uniqueness revealed 16 collisions across different authors, proving `post_link` must be used as the unique key.
2. **UTF-8 Encoding Safety:** Explicit UTF-8 reading prevented Cyrillic text corruption before translation.
3. **No Biased Deletion:** Keeping the `6,906` media-only posts with missing `Text` avoided biasing the dataset against photo/video content.
4. **42 → 6 Grouping:** Many raw labels occurred only once or twice. Grouping into 6 clean, documented categories keeps charts readable and statistical tests reliable.
5. **Reproducible Audit Trail:** `findings/cleaning_log.csv`, `findings/content_type_mapping.csv`, and `findings/hashtag_mapping_en.csv` document every decision with `0` unlogged deletions.
6. **English-First Downstream Pipeline:** Exporting `data/vk_posts_cleaned_english.csv` ensures Stages 3 and 4 run directly on a verified, readable English dataset.

---

## 3. Code Section Guide

| Script / Section | Purpose |
| :--- | :--- |
| **`R/02_cleaning.R` — Section 1** | Loads `tidyverse` and ensures `data/` and `findings/` exist. |
| **Section 2** | Runs `tools::md5sum()` on both raw CSVs, loads `vk_social_posts_dataset.csv` in UTF-8, checks dimensions, ranges, authors, and IDs. |
| **Section 3** | Audits `NA`, empty, and whitespace-only values; checks exact duplicates, duplicate `Post Link`s, and `Post ID` collisions across authors. |
| **Section 4** | Parses `Date & Time` (`tz = "UTC"` container only; logs timezone warning) and derives `year`, `hour`, and ordered `weekday` (`Mon`–`Sun`). |
| **Section 5** | Translates Russian `Time of Day` labels to English via `case_when()` using Unicode escapes. |
| **Section 6** | Maps all 42 raw `Content Type` values to 6 categories and saves `findings/content_type_mapping.csv`. |
| **Section 7** | Creates `hashtag_count`, `has_hashtag`, `engagement`, and `top25`. |
| **Section 8–9** | Saves `findings/cleaning_log.csv` and `data/vk_posts_cleaned.csv`. |
| **`R/05_english_export.R`** | Translates `"Нет"` → `"None"` and all 114 unique hashtags (`findings/hashtag_mapping_en.csv`), drops raw Russian columns, adds `has_text`, verifies `0` Cyrillic characters, and exports `data/vk_posts_cleaned_english.csv`. |

---

## 4. Five Viva Questions & Answers

**Q1. Why didn't you delete the 6,906 rows with missing `Text`?**  
**Answer:** Those are valid media-only posts (photos or videos without captions, such as `attachments:photo_no_text`). Deleting them would remove genuine visual posts and heavily bias the analysis.

**Q2. Why did you choose `Post Link` instead of `Post ID` as the unique post identifier?**  
**Answer:** Out of `23,453` rows, `Post Link` has `23,453` unique values, while `Post ID` has only `23,437` because `16` IDs repeat across different authors. `Post Link` uniquely identifies each post.

**Q3. If you used `tz = "UTC"`, why do you still state the timezone is unverified?**  
**Answer:** R needs a timezone container during parsing so it does not shift timestamps to the laptop's local clock. `tz = "UTC"` is purely a technical container — the dataset documentation does not verify whether original timestamps were recorded in Moscow time, UTC, or another zone.

**Q4. Why did you group 42 raw `Content Type` values into 6 categories?**  
**Answer:** Many raw labels were extremely rare (some with only 1 post). Grouping them using transparent rules (`findings/content_type_mapping.csv`) makes comparisons, charts, and statistical tests interpretable and reliable.

**Q5. Can we claim this dataset shows how to take a post from 0 likes to viral?**  
**Answer:** No. Every post in the dataset already has at least **`501` likes** (popular-posts selection bias). Our findings explain differences *among already-popular posts*, not how to go from 0 to 501 likes.
