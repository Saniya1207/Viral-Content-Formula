# The Viral Content Formula — Complete Work Report

**Project Type:** College Data Science Research Project (**R only**, beginner-friendly, reproducible)  
**Dataset:** [VK Filtered Social Posts with Engagement Metadata](https://www.kaggle.com/datasets/nooruzbekt/vk-social-media-posts-metadata) (by `NooruzbekT`)  
**Dataset Licence Warning:** Licence on Kaggle is **Unknown / unspecified**. **Do NOT upload raw or cleaned CSV files (`data/*.csv`, `data/*.zip`) to GitHub.**  
**Assumed Organisation Context:** *PulseMedia Digital* **(Assumed)** — fictional digital media / social content team framed solely for academic context (see [R/01_research_notes.md](../R/01_research_notes.md)).

---

## 1. Every Step Completed (Team Pipeline)

| Stage | Member | Role | Key Actions | Main Outputs |
| :---: | :--- | :--- | :--- | :--- |
| **1** | Hanzala | Research & Business Analyst | Framed assumed org context, problem statement, 8 objectives, locked 5 RQs, statistical guardrails, and licence check | `R/01_research_notes.md`, `findings/721_hanzala_dhukka.md` |
| **2** | Aniket | Data Collection & Quality | Verified both CSVs are identical (MD5 `6ca6b43805f219b21bac3f34df4cb9dc`), audited NAs/duplicates/types/ranges, parsed dates, translated `Time of Day`, grouped 42 raw `Content Type`s into 6 categories, built features | `R/02_cleaning.R`, `data/vk_posts_cleaned.csv`, `findings/cleaning_log.csv`, `findings/content_type_mapping.csv`, `findings/722_aniket_dubey.md` |
| **3** | Saniya | Data Analyst | Built author-normalized ratio (`eng_ratio_author`), ran standard `kruskal.test()` + `ε²`, `pairwise.wilcox.test()` (BH), `wilcox.test()`, `cor.test()` (Spearman), `chisq.test()` + Cramér's V | `R/03_analysis.R`, result CSVs in `findings/tables/`, `findings/723_saniya_farooqui.md` |
| **4** | Sainath | Data Visualisation | Built 6 publication-quality `ggplot2` PNGs (300 dpi, 16:9, log10 scale where needed, `n < 100` greyed out), visually inspected all 6 and fixed 4 layout details | `R/04_visualisations.R`, 6 PNGs in `visualisations/`, `findings/724_sainath_gadakh.md` |
| **5** | Shreya | Insights Consultant | Synthesized raw vs author-normalized findings, 5 evidence-based recommendations, 8 limitations, future scope, and verified references | `findings/recommendations.md`, `findings/725_shreya_gade.md` |
| **Master** | Coordinator | Integration & QA | Built `R/analysis.R` (runs `02_cleaning.R` → `05_english_export.R` → `03_analysis.R` → `04_visualisations.R`), `.gitignore`, `README.md`, `findings/work_report.md`, and verified 0 Cyrillic characters in `data/vk_posts_cleaned_english.csv` | `R/analysis.R`, `R/05_english_export.R`, `data/vk_posts_cleaned_english.csv`, `findings/hashtag_mapping_en.csv`, `.gitignore`, `README.md`, `findings/work_report.md` |

---

## 2. Dataset Verification & Cleaning Log

### Verified Raw Dataset Facts
- **Two identical CSVs in `archive.zip`:** `vk_social_posts_dataset.csv` and `vk_filtered_posts_metadata.csv` — exact same byte size (`7,984,192` bytes) and MD5 (`6ca6b43805f219b21bac3f34df4cb9dc`). Used `vk_social_posts_dataset.csv` (UTF-8).
- **Dimensions:** Raw = **`23,453` rows × `12` columns** → Cleaned = **`23,453` rows × `21` columns** (`0` rows removed).
- **Unique Identifiers:** `90` unique `author_id`s | `23,437` unique `post_id`s (`16` repeat across *different* authors) | **`23,453` unique `post_link`s** (`post_link` is the unique post key).
- **Missing Values:** Only `Text` has **`6,906` `NA`s** (0 empty strings, 0 whitespace-only strings in any column). Empty captions are valid media-only posts, so all were kept.
- **Engagement Floor Confirmed:** `likes` range from **`501` to `454,068`** (every post has ≥ 501 likes — this is a **filtered set of popular posts**). `comments`: `0`–`98,024`; `reposts`: `0`–`90,190`; `engagement = likes + comments + reposts`: min `514`, Q1 `1,156`, median **`2,037`**, Q3 **`4,146`**, max **`496,615`**.
- **Date Range:** `2011-11-07 13:42:16` to `2024-12-06 20:20:00` (`0` failed parses). Parsed with `tz = "UTC"` as a technical container only — **original timezone is unverified**. Note extreme year skew: **2024 alone has `22,661` / `23,453` posts (`96.6%`)**.
- **Time of Day Translation (0 unexpected / 0 NA):** `Утро` → `Morning` (`8,238`), `День` → `Afternoon` (`8,336`), `Вечер` → `Evening` (`4,241`), `Ночь` → `Night` (`2,638`).
- **Hashtags (`"Нет"` = 0):** `23,021` posts (`98.16%`) have `0` hashtags; **`432` posts (`1.84%`)** have ≥ 1 hashtag (`1` → 407, `2` → 20, `3` → 4, `4` → 1).
- **Top 25% Flag (`top25`):** `engagement >= 4,146` → **`5,864` posts (`25.00%`)** vs `17,589` bottom 75% posts.

### Cleaning Log (`findings/cleaning_log.csv`)

| Step | Rows Before | Rows After | Rows Removed | Reason |
| :--- | :---: | :---: | :---: | :--- |
| 1. Load raw CSV (`vk_social_posts_dataset.csv`) | 23,453 | 23,453 | 0 | Initial load (UTF-8); verified identical to `vk_filtered_posts_metadata.csv` via MD5. |
| 2. Check exact duplicate rows | 23,453 | 23,453 | 0 | No exact duplicate rows found. |
| 3. Check duplicate `Post Link`s | 23,453 | 23,453 | 0 | All 23,453 posts have unique `Post Link`s. |
| 4. Final cleaned & feature-engineered dataset | 23,453 | 23,453 | 0 | Parsed dates, translated `Time of Day`, grouped 42 content types into 6, created hashtag/engagement/`top25` features. Kept 6,906 `NA` Text rows (valid media-only posts). |

---

## 3. Content Type Mapping Summary (42 Raw → 6 Groups)

Complete row-by-row table is saved in [findings/content_type_mapping.csv](content_type_mapping.csv).

| Grouped Category | Posts (`n`) | Share | Raw Values Mapped | Key Examples |
| :--- | :---: | :---: | :---: | :--- |
| `photo` | 13,302 | 56.72% | 12 | `attachments:photo_text` (7,348), `attachments:photo_no_text` (5,347), `attachments:link,photo_text` (221) |
| `video` | 6,632 | 28.28% | 12 | `attachments:video_text` (4,030), `attachments:video_no_text` (1,358), `attachments:link,video_text` (1,022) |
| `mixed photo+video` | 1,907 | 8.13% | 5 | `attachments:photo,video_text` (1,780), `attachments:photo,video_no_text` (112) |
| `text only` | 1,377 | 5.87% | 1 | `text_only` (1,377) |
| `other` | 136 | 0.58% | 5 | `empty` (74), `attachments:poll_text` (41), `attachments:doc_text` (18) |
| `link` | 99 | 0.42% | 7 | `attachments:link_text` (68), `text_with_link` (19) |
| **Total** | **23,453** | **100%** | **42** | All 42 raw values mapped cleanly (`0` unmapped) |

---

## 4. Statistical Tests Explained Simply

Because engagement is **heavily right-skewed** (median `2,037`, max `496,615`), standard mean/t-test/ANOVA are unreliable. We used **median & IQR** and **non-parametric tests**, always reporting **effect sizes** (not just p-values, because with `N = 23,453` even tiny meaningless differences look "significant"!).

| Test | Used For | Simple Meaning | Effect Size Reported |
| :--- | :--- | :--- | :--- |
| **Kruskal-Wallis (`H`)** | Comparing **3+ groups** (Content Type, Time of Day, Weekday, Combos) | Non-parametric version of ANOVA — checks whether ranks differ across groups | **Epsilon-squared (`ε² = H/(N-1)`)** (`<0.01` negligible, `0.01–0.06` small, `0.06–0.14` medium, `≥0.14` large) |
| **Pairwise Wilcoxon (BH adjusted)** | Following up Kruskal-Wallis | Compares every pair of groups while Benjamini-Hochberg (BH) controls false positives | Adjusted p-values (`p_adj`) |
| **Two-sample Wilcoxon rank-sum** | Comparing **2 groups** (Hashtag vs No Hashtag; Text Length) | Non-parametric version of t-test — checks if one group tends to rank higher | Spearman `ρ` used for simple effect size magnitude on `hashtag_count` |
| **Spearman correlation (`ρ`)** | Numeric rank link (`hashtag_count` vs engagement) | Measures whether more hashtags move up or down monotonically with engagement | `ρ` from `-1` to `+1` |
| **Chi-square (`χ²`) of independence** | Categorical vs `top25` flag | Checks whether hitting Top 25% is related to Content Type, Hashtag, Time of Day, or Weekday | **Cramér's `V`** (`<0.10` negligible, `0.10–0.29` small for df=1/multicategory check) |

**Author-Normalization Check:** Because follower count is missing and author medians vary wildly (`736` to `55,489.5` across `90` authors; `2` to `500` posts per author), we also computed `eng_ratio_author = engagement / author_median_eng`. A value of `1.0x` means the post performed exactly at that author's typical post!

---

## 5. Meaning of Each Graph (`visualisations/`)

All 6 graphs are saved at **300 dpi, 16:9 (`12 × 6.75 in`)** with white background and colorblind-safe colours:

1. **`01_rq1_content_type_engagement.png` (RQ1):** Boxplot on a **log10 engagement scale** showing all 6 content types ordered by median, with `n` counts. Grey-highlights `link (n = 99, small)` so a tiny group isn't mistaken for a winner.
2. **`02_rq2_hashtags_engagement.png` (RQ2):** Two-panel comparison of **No Hashtag (`n = 23,021`) vs Has Hashtag (`n = 432`)** — Panel A (raw engagement, log10) shows a small gap (`2,052` vs `1,338.5`), while Panel B (author-normalized ratio with `1.0x` dashed line) shows **the gap completely disappears** (`1.000x` vs `0.964x`, `p = 0.242`).
3. **`03_rq3_posting_time.png` (RQ3):** Two-panel chart of median raw engagement by **Time of Day** and **Weekday** with exact `n` counts. Caption explicitly warns that **original timezone is unverified** and differences vanish after author-normalization.
4. **`04_rq4_content_time_heatmap.png` (RQ4):** Tile heatmap of **Content Type × Time of Day**. Only reliable combos (`n ≥ 100`, 16 tiles) are colored; small combos (`n < 100`, 8 tiles) are muted light grey `#E5E7EB` so they aren't crowned as winners.
5. **`05_rq5_top25_profile.png` (RQ5):** Horizontal bar chart showing the **% of posts reaching Top 25% (`engagement ≥ 4,146`)** by content type vs the dashed **`25%` overall baseline**. Shows `video` (`31.3%`) over-indexes while `text only` under-indexes.
6. **`06_bonus_raw_vs_author_normalized.png` (Bonus Methodological Insight):** Diverging lollipop chart comparing **author-normalized median ratio** across `content_type` and `time_of_day` vs `1.0x`. Visually proves the core Data Science lesson: author size drives most raw engagement differences!

---

## 6. Key Findings with Exact Verified Numbers

1. **RQ1 — Content Type:**
   - Raw medians: `link` (`3,457`, *n=99, small!*) > `other` (`3,214.5`, *n=136*) > `video` (`2,217`, *n=6,632*) > `photo` (`2,122`, *n=13,302*) > `mixed photo+video` (`1,813`, *n=1,907*) > `text only` (`1,305`, *n=1,377*). KW raw: `H = 607.28, df = 5, p = 5.41e-129, ε² = 0.0259 (small)`.
   - Author-normalized medians: `link` (`1.167x`, *small!*) > `mixed photo+video` (`1.087x`) > `video` (`1.059x`) > `text only` (`1.014x`) > `photo` (`0.972x`) > `other` (`0.775x`). KW author: `H = 156.99, df = 5, p = 4.35e-32, ε² = 0.0067 (negligible)`.
2. **RQ2 — Hashtags (`1.84%` used):**
   - Raw: No hashtag `2,052` vs Hashtag `1,338.5` (`Z = -9.36, p = 8.355e-21, r = 0.0611`, negligible).
   - Author-normalized: `1.000x` vs `0.964x` (`Z = -1.17, p = 0.242`, **not significant**, `r = 0.0076`, negligible).
   - Spearman `hashtag_count`: raw `ρ = -0.0611 (p = 7.55e-21)` → author-normalized `ρ = -0.0076 (p = 0.2423)`. Only `25` posts have `2+` hashtags (too small for strong claims).
3. **RQ3 — Posting Time (Timezone Unverified!):**
   - Time of Day: Raw `Afternoon` (`2,243.5`) > `Morning` (`2,024`) > `Night` (`1,904.5`) > `Evening` (`1,829`); KW raw `H = 134.01, p = 7.41e-29, ε² = 0.0057 (negligible)`. Author-normalized: `Night` (`1.019x`) vs `Afternoon` (`0.997x`); KW author **`H = 4.99, p = 0.1727` (n.s.)**.
   - Weekday: Raw `Fri` (`2,156.5`) to `Sun` (`1,903.5`); KW raw `H = 20.67, p = 0.0021, ε² = 0.0009 (negligible)`. Author-normalized: **`H = 10.02, p = 0.1238` (n.s.)**.
4. **RQ4 — Content Type × Time of Day (`n ≥ 100` reliable combos only):**
   - Top 3 reliable combos (raw): `video × Afternoon` (`n=2,415`, median `2,466`, top25 `35.69%`, author `1.064x`), `photo × Afternoon` (`n=4,783`, median `2,345`, top25 `26.41%`, author `0.960x`), `video × Morning` (`n=2,110`, median `2,335`, top25 `32.37%`, author `1.098x`).
   - KW across 16 reliable combos: raw `ε² = 0.0326 (small)` → author `ε² = 0.0070 (negligible)`. All 8 small combos (`n < 100`) excluded from winner claims.
5. **RQ5 — Top 25% (`n = 5,864`, eng ≥ `4,146`) vs Bottom 75% (`n = 17,589`):**
   - Non-circular features: `text_length` `26` vs `36` chars (`r = 0.085`, negligible), `has_hashtag` `0.94%` vs `2.14%`. *(Note: `likes`, `comments`, `reposts`, and `eng_ratio_author` are excluded as findings because they define `engagement` and `top25` — circular.)*
   - Chi-square (`top25`): `content_type` `χ² = 407.30, df = 5, p = 7.93e-86, Cramér's V = 0.1318 (small)` (`video` = `35.42%` of Top 25% posts); `time_of_day` `V = 0.0560`, `has_hashtag` `V = 0.0385`, `weekday` `V = 0.0234` (all negligible).

---

## 7. Evidence-Based Recommendations (Associational, Not Causal)

Full consulting details are in [findings/recommendations.md](recommendations.md):
1. **Prioritise `video` and `mixed photo+video` over `text only`**, since `video` (`2,217` raw, `1.059x` author ratio, `31.3%` Top 25% rate) and `mixed photo+video` (`1.087x` author ratio) perform modestly better — test with A/B experiments before fully shifting budgets.
2. **Do not rely on hashtags as a primary growth lever:** only `1.84%` of posts use them and after author-normalization there is zero significant difference (`p = 0.242`). Treat hashtags as optional discovery metadata.
3. **Avoid rigid "golden hour" schedules based on this dataset:** posting-time differences vanish after author-normalization (`p > 0.12`) and the timezone is unverified. Test timing on *your own* audience insights instead.
4. **Test content substance and concise captions via controlled A/B tests:** `text_length` shows only a negligible difference (`26` vs `36` chars, `r = 0.085`), and metadata alone explains very little of within-author performance.
5. **Benchmark every post against *your own account's median* (`eng_ratio_author`)**, not raw totals from massive pages.

---

## 8. Limitations

1. **Popular-posts selection bias:** Every post has `≥ 501` likes — low-performing posts are missing, so we cannot study what makes a post *fail* vs *go viral*.
2. **Missing follower counts & huge author inequality:** `90` authors range from `2` to `500` posts and `736` to `55,489.5` median engagement.
3. **Extreme year skew:** `22,661` / `23,453` (`96.6%`) posts are from `2024`.
4. **Unverified timezone:** Timestamps have no timezone offset metadata.
5. **Association ≠ causation:** Observational data cannot prove content type *causes* higher engagement.
6. **Tiny subgroups:** Only `432` (`1.84%`) posts have hashtags (`25` with `2+`), `link` has `n = 99`, `other` has `n = 136`.
7. **Single-platform context:** VK (VKontakte) audience and algorithm differ from Instagram, YouTube, X, or LinkedIn.
8. **Unknown Kaggle licence:** Raw and cleaned CSVs must NOT be redistributed on GitHub.

---

## 9. 15 Viva Questions & Answers

1. **Why did you use `Post Link` instead of `Post ID` to identify posts?**  
   Because `16` `Post ID`s repeat across *different* authors (`23,437` unique `Post ID`s vs `23,453` unique `Post Link`s). `Post Link` uniquely identifies every post.
2. **Why didn't you delete the `6,906` rows with missing `Text`?**  
   Because those are valid media-only posts (e.g., photos or videos with no caption). Deleting them would bias the dataset against visual posts.
3. **Why use median and IQR instead of mean and standard deviation?**  
   Engagement is heavily right-skewed (median `2,037`, max `496,615`). A few mega-viral posts inflate the mean, whereas median and IQR describe the typical post accurately.
4. **Why use Kruskal-Wallis and Wilcoxon instead of ANOVA and t-test?**  
   ANOVA and t-test assume normality and equal variance. Our skewed engagement data violates those assumptions, so we used non-parametric rank-based tests.
5. **Why is reporting effect sizes essential when `N = 23,453`?**  
   With a huge sample size, even a tiny practically meaningless difference gives a tiny `p`-value (like `p = 0.0021` for weekday with `ε² = 0.0009`). Effect size tells us *how big* the difference actually is.
6. **What is author-normalization and why did you do it?**  
   Follower count is missing, and author medians vary from `736` to `55,489.5`. Dividing each post's engagement by its own author's median (`eng_ratio_author`) checks whether a post beat *that author's* typical post.
7. **How did results change after author-normalization?**  
   Hashtag (`p = 0.242`), time of day (`p = 0.1727`), and weekday (`p = 0.1238`) differences completely disappeared. Content type shrank from small (`ε² = 0.0259`) to negligible (`ε² = 0.0067`).
8. **How did you keep the R scripts simple and beginner-friendly?**  
   Every script uses only `tidyverse`, `scales`, and standard built-in R functions (`kruskal.test`, `wilcox.test`, `pairwise.wilcox.test`, `cor.test`, `chisq.test`, `theme_minimal`) with no complicated custom math wrappers.
9. **Why did you check `MD5` hashes of the two CSVs?**  
   To prove mathematically that `vk_social_posts_dataset.csv` and `vk_filtered_posts_metadata.csv` are byte-for-byte identical before choosing one.
10. **Why did you NOT declare `link` (`3,457` median) as the best content type?**  
    It only has `n = 99` posts (`0.42%` of the dataset). Small groups can show extreme medians purely by chance, so we flagged `n < 100` groups.
11. **What does the `≥ 501` likes floor mean for your conclusion?**  
    It introduces popular-posts selection bias — we only observe already-popular posts, not normal/low-performing posts.
12. **Why did you use a log10 scale on engagement boxplots?**  
    Without a log scale, outliers up to `496,615` squash the boxes (`1,000–4,000`) into an unreadable flat line. Log10 makes all medians and IQRs visible.
13. **What does Cramér's `V = 0.1318` for `top25` vs `content_type` mean?**  
    There is a real but **small** association between content type and hitting the Top 25% (`engagement ≥ 4,146`), mainly driven by `video` (`31.3%` Top 25% rate) vs `text only`.
14. **Can you say posting videos *causes* higher engagement?**  
    No. This is observational data — **association is not causation**. Other unmeasured factors (budget, topic, creator fame, algorithm) could explain it.
15. **Why shouldn't you upload the CSV files to GitHub?**  
    The Kaggle dataset's licence is **Unknown / unspecified**, meaning there is no explicit permission to redistribute the data publicly. We added `.gitignore` to prevent accidental upload.

---

## 10. How to Run the Code

1. Open RStudio with working directory set to `Viral-Content-Formula/`.
2. Install required packages (once):
   ```r
   install.packages(c("tidyverse", "scales"))
   ```
3. Run the master pipeline:
   ```r
   source("R/analysis.R")
   ```
   This executes `R/02_cleaning.R` → `R/05_english_export.R` → `R/03_analysis.R` → `R/04_visualisations.R` in order and regenerates `data/vk_posts_cleaned.csv`, `data/vk_posts_cleaned_english.csv`, `findings/cleaning_log.csv`, `findings/content_type_mapping.csv`, all result CSVs in `findings/tables/`, and all 6 PNGs in `visualisations/`.
