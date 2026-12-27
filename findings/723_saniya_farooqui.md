# Member Report — Saniya Farooqui (723)

**Role:** Data Analyst  
**Stage:** 3 of 5  
**Project:** *The Viral Content Formula: Analysing Engagement Drivers in High-Performing VK Social Media Posts* (R only)  
**Script:** [`R/03_analysis.R`](../R/03_analysis.R)  
**Language:** R (`tidyverse` + base R `stats` — no extra packages required)

---

## 1. What Was Done

Ran the complete descriptive and non-parametric statistical analysis directly on **`data/vk_posts_cleaned_english.csv`** (`23,453` rows × `20` columns, 100% English, **`90` unique authors**) and saved all **16 result tables** in `findings/tables/`.

Because **follower counts are missing** and author size varies widely (`2` to `500` posts per author; `author_median_eng` from **`736`** to **`55,489.5`**, median `1,654`), every Research Question was analysed on **two metrics**:
1. **Raw engagement** (`likes + comments + reposts`)
2. **Author-normalized ratio** (`eng_ratio_author = engagement / author_median_eng`, where `1.0x` = exactly that author's typical post)

### Overall Distributions (Min / Q1 / Median / Q3 / Max)
- **`engagement`:** `514` / `1,156` / **`2,037`** / `4,146` / `496,615` (IQR `2,990`)
- **`likes`:** `501` / `821` / **`1,444`** / `3,050` / `454,068`
- **`comments`:** `0` / `9` / **`28`** / `86` / `98,024`
- **`reposts`:** `0` / `123` / **`335`** / `886` / `90,190`
- **`text_length`:** `0` / `0` / **`34`** / `139` / `15,746`
- **`author_n_posts` (90 authors):** `2` / `123` / `258` / `420` / `500`

### Verified Results — All 5 Research Questions

#### RQ1: Content Type vs Engagement
- **Raw median:** `link` (`3,457`, *n = 99, small group!*) > `other` (`3,214.5`, *n = 136*) > `video` (`2,217`, *n = 6,632*) > `photo` (`2,122`, *n = 13,302*) > `mixed photo+video` (`1,813`, *n = 1,907*) > `text only` (`1,305`, *n = 1,377*).
- **Kruskal-Wallis (raw):** `H = 607.28`, `df = 5`, `p = 5.41e-129`, **`ε² = 0.0259` (small)**, `η²(H) = 0.0257`.
- **Kruskal-Wallis (author-normalized):** `H = 156.99`, `df = 5`, `p = 4.35e-32`, **`ε² = 0.0067` (negligible)**, `η²(H) = 0.0065`.
- **What changed after author-normalization:** `other` flipped from `#2` raw (`3,214.5`) to **lowest (`0.775x`)** within its own authors. Among reliable groups (`n ≥ 100`), **`mixed photo+video` (`1.087x`)** and **`video` (`1.059x`)** slightly exceeded `text only` (`1.014x`) and `photo` (`0.972x`). Small group `link` (`1.167x`, `n = 99`) is flagged and not treated as a winner.

#### RQ2: Hashtags vs Engagement
- **Has Hashtag (`TRUE`: `n = 432` [1.84%] vs `FALSE`: `n = 23,021` [98.16%]):**
  - **Raw:** `2,052` (no hashtag) vs `1,338.5` (hashtag) (`Z = -9.36`, `p = 8.355e-21`, **`r = 0.0611`, negligible**).
  - **Author-normalized:** `1.000x` vs `0.964x` (`Z = -1.17`, **`p = 0.242` — NOT significant**, **`r = 0.0076`, negligible**).
- **What changed after author-normalization:** The raw difference **disappears completely**. After controlling for each author's baseline, there is no evidence of either a hashtag boost or penalty.
- **Counts & buckets:** `0` (`n = 23,021`, median `2,052`, ratio `1.000x`) | `1` (`n = 407`, median `1,366`, ratio `0.965x`) | `2+` (`n = 25`, flagged `small_group_lt30 = TRUE`; `2`: 20, `3`: 4, `4`: 1).
- **Spearman correlation:** Raw `ρ = -0.0611` (`p = 7.55e-21`, negligible); Author-normalized `ρ = -0.0076` (**`p = 0.2423`, NOT significant**, negligible).

#### RQ3: Posting Time (Time of Day, Weekday, Hour) — *Timezone Unverified*
- **Time of Day:**
  - **Raw:** `Afternoon` (`2,243.5`) > `Morning` (`2,024`) > `Night` (`1,904.5`) > `Evening` (`1,829`). KW: `H = 134.01`, `p = 7.41e-29`, **`ε² = 0.0057` (negligible)**.
  - **Author-normalized:** `Night` (`1.019x`) > `Morning` (`1.000x`) > `Evening` (`0.998x`) > `Afternoon` (`0.997x`). KW: `H = 4.99`, **`p = 0.1727` — NOT significant**, **`ε² = 0.0002` (negligible)**.
- **Weekday:**
  - **Raw:** `Fri` (`2,156.5`) > `Mon` (`2,111`) > `Thu` (`2,051`) > `Sat` (`2,034`) > `Wed` (`2,016.5`) > `Tue` (`2,013`) > `Sun` (`1,903.5`). KW: `H = 20.67`, `p = 0.0021`, **`ε² = 0.0009` (negligible)**.
  - **Author-normalized:** `Fri` (`1.048x`) to `Tue` (`0.985x`). KW: `H = 10.02`, **`p = 0.1238` — NOT significant**, **`ε² = 0.0004` (negligible)**.
- **What changed:** Both Time of Day and Weekday differences disappear after controlling for each author's baseline (`p > 0.12`), and the **original timezone is unverified**.
- Hourly summary (`0–23`) saved to `findings/tables/rq3_hourly_summary.csv`.

#### RQ4: Content Type × Time of Day Combinations
- Compared only the **`16` reliable combinations (`n ≥ 100`)**; excluded `8` small combinations (`n < 100`) from winner claims.
- **Top 3 reliable combos (raw):**
  1. `video × Afternoon` (`n = 2,415`, median **`2,466`**, Top 25% **`35.69%`**, author ratio `1.064x`)
  2. `photo × Afternoon` (`n = 4,783`, median `2,345`, Top 25% `26.41%`, author ratio `0.960x`)
  3. `video × Morning` (`n = 2,110`, median `2,335`, Top 25% `32.37%`, author ratio `1.098x`)
- **Kruskal-Wallis (16 reliable combos):** Raw `H = 757.98`, `df = 15`, `p = 8.01e-152`, **`ε² = 0.0326` (small)**; Author-normalized `H = 163.14`, `df = 15`, `p = 5.80e-27`, **`ε² = 0.0070` (negligible)**.

#### RQ5: Top 25% (`n = 5,864`, `engagement ≥ 4,146`) vs Bottom 75% (`n = 17,589`)
- **Non-circular profile:** *(Note: `likes`, `comments`, `reposts`, and `eng_ratio_author` are excluded as findings because they mathematically define `engagement` and `top25` — treating them as findings would be circular.)*
  - `text_length`: `26` vs `36` chars (Wilcoxon **`r = 0.085`**, negligible)
  - `has_hashtag`: `0.94%` vs `2.14%`
- **Chi-square tests (`top25` flag):**
  - vs **`content_type`**: `χ² = 407.30`, `df = 5`, `p = 7.93e-86`, **`Cramér's V = 0.1318` (small)** — `video` reaches Top 25% **`31.32%`** of the time (`35.42%` of Top 25% vs `25.90%` of Bottom 75%), while `text only` reaches Top 25% only **`8.28%`** of the time.
  - vs `time_of_day`: `χ² = 73.46`, `df = 3`, `p = 7.74e-16`, `V = 0.0560` (negligible).
  - vs `has_hashtag`: `χ² = 34.68`, `df = 1`, `p = 3.88e-09`, `V = 0.0385` (negligible).
  - vs `weekday`: `χ² = 12.88`, `df = 6`, `p = 0.0450`, `V = 0.0234` (negligible).

---

## 2. Why It Was Done

1. **Author-Normalization:** Because follower counts are missing, comparing raw engagement across unequal authors is misleading. Dividing by each author's median checks whether patterns persist *within* accounts.
2. **Non-Parametric Tests + Effect Sizes:** Skewed data violates t-test/ANOVA assumptions, and large `N = 23,453` makes tiny differences look statistically significant (`p < 0.05`). Effect sizes (`ε²`, `r`, `ρ`, `Cramér's V`) measure practical importance.
3. **Exact Tie-Corrected `Z` in `wilcox_r()`:** Converting `wilcox.test()`'s `p`-value via `qnorm(p/2)` underflowed to `p = 0` for large `N`. Replacing it with the exact tie-corrected Mann-Whitney rank-sum `Z` formula fixed the effect size calculation (matching Spearman `ρ` to 4 decimal places).
4. **Small-Group Guardrails:** `link` (`n = 99`), `2+` hashtags (`n = 25`), and small combos (`n < 100`) were clearly flagged so noisy small samples are never presented as winners.

---

## 3. Code Section Guide (`R/03_analysis.R`)

| Section | Purpose | Saved Outputs (`findings/tables/`) |
| :--- | :--- | :--- |
| **Section 1** | Loads `data/vk_posts_cleaned_english.csv`, sets ordered factors, computes per-author summary & `eng_ratio_author`, prints distributions. | `author_summary.csv` |
| **Section 2** | Defines effect-size helper functions: `kw_effect_size()`, `wilcox_r()` (exact tie-corrected `Z`), `cramers_v()`, `pairwise_wilcox_tidy()` (BH). | — |
| **Section 3** | RQ1: Content type summary, Kruskal-Wallis (raw & author), BH pairwise Wilcoxon. | `rq1_content_type_summary.csv`, `rq1_pairwise_raw.csv`, `rq1_pairwise_author.csv` |
| **Section 4** | RQ2: `has_hashtag` summary & Wilcoxon (`r`), exact + bucketed counts (`0`, `1`, `2+`), Spearman correlation. | `rq2_has_hashtag_summary.csv`, `rq2_hashtag_count_summary.csv` |
| **Section 5** | RQ3: Time of day, weekday, and hour (`0–23`) summaries, KW + BH pairwise Wilcoxon. | `rq3_time_of_day_summary.csv`, `rq3_tod_pairwise_*.csv`, `rq3_weekday_summary.csv`, `rq3_weekday_pairwise_*.csv`, `rq3_hourly_summary.csv` |
| **Section 6** | RQ4: Content type × time of day combos, `n ≥ 100` reliable flag, KW across 16 reliable combos. | `rq4_combo_summary.csv` |
| **Section 7** | RQ5: Chi-square + Cramér's `V`, Top 25% vs Bottom 75% categorical share profile & `text_length` Wilcoxon (non-circular predictors). | `rq5_top25_comparison.csv` |
| **Section 8** | Consolidates all 18 hypothesis tests into one master summary table. | `tests_summary.csv` |

---

## 4. Five Viva Questions & Answers

**Q1. Why did you use median, Kruskal-Wallis, and Wilcoxon instead of mean, ANOVA, and t-test?**  
**Answer:** Engagement is heavily right-skewed (median `2,037`, max `496,615`). A few extreme viral posts distort the mean and break normality assumptions. Median/IQR and non-parametric rank-based tests remain accurate and robust.

**Q2. What is author-normalization (`eng_ratio_author`) and how did it change the results?**  
**Answer:** Because follower counts are missing, each post's engagement is divided by its own author's median (`1.0x` = typical post for that author). After normalization, **hashtags (`p = 0.242`)**, **time of day (`p = 0.173`)**, and **weekday (`p = 0.124`)** all become statistically non-significant, and content type drops from small (`ε² = 0.0259`) to negligible (`ε² = 0.0067`).

**Q3. How can a `p`-value be tiny (`p < 0.001`) while the effect size is `negligible`?**  
**Answer:** With `N = 23,453`, even a minuscule, practically unimportant difference can produce `p < 0.001`. The `p`-value tests whether an effect could be due to chance; **effect size** (`ε²`, `r`, `Cramér's V`) measures *how large* it actually is.

**Q4. Why wasn't `other × Afternoon` (median `5,344`) declared the RQ4 winner?**  
**Answer:** It has only **`n = 40` posts** (`n < 100`). In small groups, a couple of viral outliers can skew the median. Applying the `n ≥ 100` rule keeps focus on reliable combinations like `video × Afternoon` (`n = 2,415`, median `2,466`, Top 25% `35.69%`).

**Q5. How did you fix the Wilcoxon effect-size calculation for large `N`?**  
**Answer:** `wilcox.test()` can underflow `p` to exact `0` at `N = 23,453`, which breaks `qnorm(p/2)`. Using the exact tie-corrected Mann-Whitney rank-sum `Z` formula directly from ranks gave accurate `Z = -9.36` and `r = 0.0611`, matching Spearman `ρ = -0.0611`.
