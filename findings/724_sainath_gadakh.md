# Member Report — Sainath Gadakh (724)

**Role:** Data Visualisation Specialist  
**Stage:** 4 of 5  
**Project:** *The Viral Content Formula: Analysing Engagement Drivers in High-Performing VK Social Media Posts* (R only)  
**Script:** [`R/04_visualisations.R`](../R/04_visualisations.R)  
**Outputs:** 6 publication-quality PNG charts in `visualisations/` (300 dpi, 16:9)

---

## 1. What Was Done

Built **6 clean, presentation-ready PNG charts** in `visualisations/` using Stage 3 summary tables (`findings/tables/*.csv`) and the verified English dataset **`data/vk_posts_cleaned_english.csv`** (`n = 23,453` posts, `0` Cyrillic characters).

- All values are **computed dynamically in R** (no hardcoded chart data).
- Uses only **`tidyverse` + `scales`** (no extra packages such as `patchwork` or `ggrepel`), so it runs smoothly on a fresh RStudio installation.
- Uses only **relative paths**.
- Every PNG was **visually inspected** after rendering to confirm zero overlaps, no clipped titles, and readable labels.

**Four layout fixes applied after visual inspection:**
1. **Graph 1 (`01_rq1_content_type_engagement.png`):** Moved the `"Overall median: 2,037"` annotation off the `text only` boxplot into a clean white-backed pill in the right margin.
2. **Graph 2 (`02_rq2_hashtags_engagement.png`):** Updated the conditional y-axis formatter so Panel B's bottom tick displays **`0.01x`** instead of rounding to `0x`.
3. **Graph 5 (`05_rq5_top25_profile.png`):** Added crisp white pill backing (`geom_label`) behind bar labels so the orange dashed `25%` baseline line passes cleanly behind them.
4. **Graph 6 (`06_bonus_raw_vs_author_normalized.png`):** Wrapped facet strip titles onto two lines to avoid edge clipping and displayed 3 decimals on Panel B (`0.997x`, `0.998x`, `1.000x`, `1.019x`).

---

## 2. Why These Design Choices Were Made

1. **`log10` scale (`scale_y_log10()`):** Engagement is heavily right-skewed (`514` to `496,615`). A linear scale crushes the IQRs into flat lines; `log10` with readable comma labels keeps every distribution visible.
2. **Colorblind-safe palette (Okabe-Ito inspired):** Uses blue (`#0072B2`), teal (`#009E73`), amber (`#E69F00`), orange (`#D55E00`), and sky blue (`#56B4E9`) for accessibility and projector clarity.
3. **Neutral grey for small groups (`n < 100`):** Grey-shading tiny groups (`link`, `n = 99`; small heatmap cells) prevents viewers from mistaking noisy outliers for winning categories.
4. **16:9 widescreen @ 300 dpi (`12 × 6.75 in`):** Fits standard slides and print reports cleanly with zero pixelation.
5. **Raw + Author-Normalized views:** Showing both makes it immediately clear how baseline author differences affect conclusions when follower counts are missing.

---

## 3. Explanation of All 6 Graphs

1. **`visualisations/01_rq1_content_type_engagement.png` (RQ1):** Boxplot (`log10` scale) ordered by median raw engagement. Among reliable groups (`n ≥ 100`), `video` (`2,217`) and `photo` (`2,122`) lead while `text only` (`1,305`) lags (`ε² = 0.0259`, small). `link (n = 99, small)` is greyed out.
2. **`visualisations/02_rq2_hashtags_engagement.png` (RQ2):** Two-panel faceted boxplot comparing `No Hashtag (n = 23,021)` vs `Has Hashtag (n = 432, 1.84%)`. Panel A shows a small raw gap (`2,052` vs `1,338.5`, `r = 0.061`); Panel B shows the gap **completely disappears** after author-normalization (`1.000x` vs `0.964x`, `p = 0.242`, not significant).
3. **`visualisations/03_rq3_posting_time.png` (RQ3):** Two-panel bar chart of median raw engagement by `Time of Day` and `Weekday` with post counts (`n`) and overall median line (`2,037`). Explicitly warns that **original timezone is unverified** and effects vanish after author-normalization (`p = 0.173`, `p = 0.124`).
4. **`visualisations/04_rq4_content_time_heatmap.png` (RQ4):** Heatmap of `Content Type × Time of Day`. Only the 16 reliable combos (`n ≥ 100`) are coloured (`video × Afternoon` `2,466`, `photo × Afternoon` `2,345`, `video × Morning` `2,335`); all 8 small combos (`n < 100`) are muted grey `#E5E7EB`.
5. **`visualisations/05_rq5_top25_profile.png` (RQ5):** Horizontal bar chart of `% reaching Top 25% (engagement ≥ 4,146)` by `content_type` vs the dashed `25%` baseline (`Cramér's V = 0.132`, small). `video` (`31.3%`) exceeds baseline while `text only` (`8.3%`) falls far below. `link (n = 99, small)` is greyed out.
6. **`visualisations/06_bonus_raw_vs_author_normalized.png` (Bonus Insight):** Two-panel diverging lollipop chart centered at `1.0x`. Visually shows `other` flipping from `#2` raw to **`0.775x`** (lowest author-normalized), `text only` recovering to **`1.014x`**, and all `time_of_day` medians sitting tightly around `1.00x`.

---

## 4. Code Section Guide (`R/04_visualisations.R`)

| Section | Output Created |
| :--- | :--- |
| Section 1 | Loads `data/vk_posts_cleaned_english.csv`, computes author-normalized ratio, uses simple `theme_minimal()` |
| Section 2 | `visualisations/01_rq1_content_type_engagement.png` |
| Section 3 | `visualisations/02_rq2_hashtags_engagement.png` |
| Section 4 | `visualisations/03_rq3_posting_time.png` |
| Section 5 | `visualisations/04_rq4_content_time_heatmap.png` |
| Section 6 | `visualisations/05_rq5_top25_profile.png` |
| Section 7 | `visualisations/06_bonus_raw_vs_author_normalized.png` |

---

## 5. Five Viva Questions & Answers

**Q1. Why use a `log10` scale instead of a normal linear scale on engagement boxplots?**  
**Answer:** Most posts sit between `1,000` and `4,000`, while viral outliers reach `496,615`. On a linear scale, all boxes get squashed into flat lines; `log10` makes every median and IQR readable.

**Q2. Why is `link (n = 99)` shaded grey even though it has the highest median?**  
**Answer:** It represents only `0.42%` of the dataset (`n < 100`). Small groups can look unusually high purely from a few outliers, so greying it out avoids misleading viewers.

**Q3. Why don't we claim a hashtag penalty in Graph 2 when raw `p = 8.4e-21`?**  
**Answer:** First, the raw effect size is negligible (`r = 0.061`). Second, after author-normalization the difference disappears completely (`p = 0.242`, not significant).

**Q4. Why did you mute `n < 100` tiles in the RQ4 heatmap?**  
**Answer:** Colouring `other × Afternoon (n = 40)` dark blue would falsely make it look like the winning slot. Neutral grey directs attention to reliable combinations (`n ≥ 100`).

**Q5. Why didn't you use extra packages like `patchwork` or `ggrepel`?**  
**Answer:** Standard `ggplot2` faceting (`facet_wrap`) achieves clean multi-panel layouts while keeping dependencies minimal (`tidyverse` + `scales`) so the code runs reliably on any fresh RStudio setup.
