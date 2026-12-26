# Insights, Practical Recommendations & Limitations

**Project:** *The Viral Content Formula: Analysing Engagement Drivers in High-Performing VK Social Media Posts*  
**Stage:** 5 of 5 (Insights, Recommendations & Reporting)  
**Author:** Shreya (Insights Consultant)  
**Stack:** R only (`tidyverse`, `scales`, base `stats`)  
**Dataset Scope:** `23,453` unique public VK posts across `90` authors (`2011-11-07` to `2024-12-06`; **96.6%** from 2024), all with **≥ 501 likes**.  
**Assumed Organisation Context:** *PulseMedia Digital* **(Assumed)** — a fictional digital media / social media content team used strictly for academic framing (see [01_research_notes.md](../R/01_research_notes.md)).

---

## 1. Executive Summary

> **Headline Finding:** **Author size strongly confounds raw social media engagement.** Once each post is normalized against its own author's typical baseline (`eng_ratio_author = engagement / author_median_eng`), raw differences for **hashtags** and **posting time (time of day and weekday)** disappear completely (`p > 0.12`, negligible effect sizes), and the **content type** effect shrinks from **small** (`ε² = 0.0259`) to **negligible** (`ε² = 0.0067`).

In raw terms across `23,453` already-popular VK posts (overall median engagement `2,037`, IQR `2,990`; Top 25% cutoff `≥ 4,146`), **visual formats (`video` and `photo`)** outperform **`text only`** posts, and **`Afternoon`** posts look slightly higher than other times of day. However, because **follower counts are missing** and the `90` authors vary massively in typical reach (`author_median_eng` from `736` to `55,489.5`, with `2` to `500` posts per author), raw medians reflect *who* posts certain formats and *when* large accounts post—not a magic "viral formula."

For the assumed content team (*PulseMedia Digital* **(Assumed)**), the honest takeaway is reassuring and practical: **invest in visual quality, shareability (reposts), and consistent publishing rather than chasing exact clock hours or obsessing over hashtag counts.**

---

## 2. Key Findings by Research Question (RQ1–RQ5)

All numbers below are pulled directly from verified Stage 3 tables in `findings/tables/*.csv` and illustrated in Stage 4 graphs in `visualisations/*.png` (see [member_sainath.md](member_sainath.md)).

> **Small-Group Guardrail:** Categories with `n < 100` (such as `link`, `n = 99`) or `n < 30` (such as `2+` hashtags, `n = 25`) are **flagged and never presented as winners**, because a few viral outliers can distort small-sample medians.

### RQ1: Which content type has the highest engagement?
*(Table: [rq1_content_type_summary.csv](tables/rq1_content_type_summary.csv) | Graph: `visualisations/01_rq1_content_type_engagement.png`)*

| Content Type | Posts (`n`, `%`) | Raw Median (IQR) | Top 25% Rate | Author-Normalized Median (IQR) | Note |
|---|---:|---:|---:|---:|---|
| `link` | `99` (`0.42%`) | `3,457` (`5,364.5`) | `41.41%` | `1.167` (`1.305`) | **Small group (`n < 100`) — not a winner** |
| `other` | `136` (`0.58%`) | `3,214.5` (`3,349.25`) | `30.15%` | **`0.775`** (`0.514`) | Drops to **lowest** after normalization |
| `video` | `6,632` (`28.28%`) | **`2,217`** (`4,393.5`) | **`31.32%`** | `1.059` (`1.412`) | Reliable strong performer |
| `photo` | `13,302` (`56.72%`) | `2,122` (`2,873.75`) | `24.33%` | `0.972` (`0.785`) | Most common format |
| `mixed photo+video` | `1,907` (`8.13%`) | `1,813` (`2,126`) | `18.62%` | **`1.087`** (`1.107`) | Slightly higher relative to own author |
| `text only` | `1,377` (`5.87%`) | `1,305` (`1,186`) | `8.28%` | `1.014` (`0.88`) | Lowest raw, near baseline per author |

- **Raw test (Kruskal-Wallis):** `H = 607.277`, `df = 5`, `p = 5.414e-129`, **`ε² = 0.0259` (small effect)**.
- **Author-normalized test (Kruskal-Wallis):** `H = 156.985`, `df = 5`, `p = 4.345e-32`, **`ε² = 0.0067` (negligible effect)**.
- **Interpretation:** Among reliable groups (`n ≥ 100`), `video` (`2,217`) and `photo` (`2,122`) lead in raw engagement, while `text only` (`1,305`) trails. Yet once normalized per author, **`other` flips from #2 raw to dead last (`0.775x`)**, **`text only` recovers to `1.014x`**, and **`mixed photo+video` (`1.087x`) and `video` (`1.059x`) sit only modestly above `1.0x`** (see `visualisations/06_bonus_raw_vs_author_normalized.png`). Content format alone explains very little of within-author variance.

---

### RQ2: Do posts with hashtags perform differently, and does the number matter?
*(Tables: [rq2_has_hashtag_summary.csv](tables/rq2_has_hashtag_summary.csv), [rq2_hashtag_count_summary.csv](tables/rq2_hashtag_count_summary.csv) | Graph: `visualisations/02_rq2_hashtags_engagement.png`)*

| Hashtag Group | Posts (`n`, `%`) | Raw Median (IQR) | Top 25% Rate | Author-Normalized Median (IQR) | Note |
|---|---:|---:|---:|---:|---|
| No hashtag (`0`) | `23,021` (`98.16%`) | `2,052` (`3,013`) | `25.23%` | `1.000` (`0.95`) | Baseline majority |
| Has hashtag (`TRUE`) | `432` (`1.84%`) | `1,338.5` (`2,023.75`) | `12.73%` | `0.964` (`0.902`) | Very small share of posts |
| `1` hashtag | `407` (`1.74%`) | `1,366` (`2,020`) | `12.29%` | `0.965` (`0.905`) | Reliable count |
| `2+` hashtags | `25` (`0.11%`) | `1,077` (`1,746`) | `20.00%` | `0.888` (`0.677`) | **Tiny (`n < 30`) — unreliable** (`2`: n=20, `3`: n=4, `4`: n=1) |

- **Presence — Wilcoxon (raw):** `W = 6,276,809.5`, `p = 8.355e-21`, **`r = 0.0611` (negligible)**.
- **Presence — Wilcoxon (author-normalized):** `W = 5,135,673`, **`p = 0.242` (NOT significant)**, **`r = 0.0076` (negligible)**.
- **Count — Spearman (raw):** `rho = -0.0611`, `p = 7.548e-21` (negligible).
- **Count — Spearman (author-normalized):** `rho = -0.0076`, **`p = 0.2423` (NOT significant)**, negligible.
- **Interpretation:** In raw terms, hashtagged posts look weaker (`1,338.5` vs `2,052`). **That gap vanishes after author normalization (`0.964x` vs `1.000x`, `p = 0.242`).** Smaller accounts simply used hashtags slightly more often. Because only `1.84%` (`n = 432`) of posts include any hashtag—and only `25` posts have `2+`—this dataset provides **no credible evidence of a hashtag penalty or boost**.

---

### RQ3: Which time of day and weekday perform best? *(Timezone Unverified)*
*(Tables: [rq3_time_of_day_summary.csv](tables/rq3_time_of_day_summary.csv), [rq3_weekday_summary.csv](tables/rq3_weekday_summary.csv) | Graph: `visualisations/03_rq3_posting_time.png`)*

| Time of Day | Posts (`n`, `%`) | Raw Median (IQR) | Top 25% Rate | Author-Normalized Median (IQR) |
|---|---:|---:|---:|---:|
| `Morning` | `8,238` (`35.13%`) | `2,024` (`2,898.75`) | `24.68%` | `1.000` (`0.918`) |
| `Afternoon` | `8,336` (`35.54%`) | `2,243.5` (`3,356.5`) | `27.89%` | `0.997` (`0.953`) |
| `Evening` | `4,241` (`18.08%`) | `1,829` (`2,638`) | `21.62%` | `0.998` (`0.938`) |
| `Night` | `2,638` (`11.25%`) | `1,904.5` (`2,605.75`) | `22.33%` | `1.019` (`1.102`) |

- **Time of Day — KW (raw):** `H = 134.006`, `df = 3`, `p = 7.408e-29`, **`ε² = 0.0057` (negligible)**.
- **Time of Day — KW (author-normalized):** `H = 4.988`, `df = 3`, **`p = 0.1727` (NOT significant)**, **`ε² = 0.0002` (negligible)**.
- **Weekday (raw medians):** `Fri` `2,156.5` (`n = 3,586`), `Mon` `2,111` (`3,345`), `Thu` `2,051` (`3,548`), `Sat` `2,034` (`3,060`), `Wed` `2,016.5` (`3,474`), `Tue` `2,013` (`3,390`), `Sun` `1,903.5` (`3,050`).
- **Weekday — KW (raw):** `H = 20.6667`, `df = 6`, `p = 0.002105`, **`ε² = 0.0009` (negligible)**.
- **Weekday — KW (author-normalized):** `H = 10.0212`, `df = 6`, **`p = 0.1238` (NOT significant)**, **`ε² = 0.0004` (negligible)**.
- **Interpretation:** Neither time of day nor weekday shows a meaningful effect once author size is controlled (`p = 0.173` and `p = 0.124`). Combined with the fact that the **original timestamp timezone is unverified**, exact clock-hour posting rules cannot be responsibly recommended from this dataset.

---

### RQ4: Which content type + time combination performs best?
*(Table: [rq4_combo_summary.csv](tables/rq4_combo_summary.csv) | Graph: `visualisations/04_rq4_content_time_heatmap.png`)*

Only the **`16` reliable combinations (`n ≥ 100`)** were tested and compared. All `8` `link` and `other` combinations (`n = 3` to `71`, e.g., `other × Afternoon`, `n = 40`, raw median `5,344`) are excluded from winner claims.

- **Top 3 reliable combinations by raw median:**
  1. **`video × Afternoon`**: `n = 2,415` (`10.3%`), raw median `2,466` (IQR `6,326`), Top 25% `35.69%`, author ratio `1.064` (IQR `1.406`)
  2. **`photo × Afternoon`**: `n = 4,783` (`20.39%`), raw median `2,345` (IQR `3,077.5`), Top 25% `26.41%`, author ratio `0.960` (IQR `0.782`)
  3. **`video × Morning`**: `n = 2,110` (`9.0%`), raw median `2,335` (IQR `4,742.25`), Top 25% `32.37%`, author ratio `1.098` (IQR `1.479`)
- **Lowest reliable combination:** `text only × Evening` (`n = 203`, raw median `1,125`, Top 25% `6.4%`, author ratio `0.893`).
- **Kruskal-Wallis (16 reliable combos):** Raw `H = 757.9768`, `df = 15`, `p = 8.014e-152`, **`ε² = 0.0326` (small)**; Author-normalized `H = 163.136`, `df = 15`, `p = 5.805e-27`, **`ε² = 0.0070` (negligible)**.
- **Author-normalized nuance:** Within authors, differences flatten tightly around `1.0x` (e.g., `text only × Night` `1.195x`, `mixed photo+video × Evening` `1.122x`, `mixed photo+video × Morning` `1.112x`, `video × Morning` `1.098x`), confirming that format + time alone does not drive breakout performance.

---

### RQ5: What do the top 25% posts have in common?
*(Table: [rq5_top25_comparison.csv](tables/rq5_top25_comparison.csv) | Graph: `visualisations/05_rq5_top25_profile.png`)*

Comparing **Top 25%** (`n = 5,864`, `engagement ≥ 4,146`) vs **Bottom 75%** (`n = 17,589`):

| Feature | Top 25% Median (IQR) | Bottom 75% Median (IQR) | Test / Effect Size |
|---|---:|---:|---|
| `likes` | `5,418` (`6,513.25`) | `1,070` (`1,017`) | Component of outcome |
| `comments` | `97` (`323`) | `21` (`45`) | Component of outcome |
| `reposts` | `1,405.5` (`2,372.75`) | `230` (`434`) | **~6.1× higher** |
| `text_length` (chars) | `26` (`104`) | `36` (`154`) | Wilcoxon `r = 0.085` (**negligible**) |
| `has_hashtag` | `0.94%` (`n = 55`) | `2.14%` (`n = 377`) | `χ² = 34.68`, `V = 0.0385` (**negligible**) |
| `eng_ratio_author` | **`2.362`** (`2.799`) | `0.847` (`0.548`) | Wilcoxon **`r = 0.5791` (large)** |

- **Categorical associations with Top 25% tier (Chi-square):**
  - `content_type`: `χ² = 407.2983`, `df = 5`, `p = 7.928e-86`, **`Cramér's V = 0.1318` (small)** — among reliable groups (`n ≥ 100`), `video` is clearly over-represented (`35.42%` of Top 25% vs `25.9%` of Bottom 75%; `31.32%` reach Top 25%), `photo` dominates by sheer volume (`55.18%` of Top 25%; `24.33%` hit rate), and `text only` is under-represented (`8.28%` hit rate; `1.94%` of Top 25% vs `7.18%` of Bottom 75%). (`link`, `n = 99`, `41.41%` — small group, not generalized.)
  - `time_of_day`: `χ² = 73.4627`, `df = 3`, `p = 7.737e-16`, `V = 0.056` (**negligible**).
  - `weekday`: `χ² = 12.8776`, `df = 6`, `p = 0.04502`, `V = 0.0234` (**negligible**).
- **Takeaway:** Top 25% posts are distinguished primarily by **stronger breakout relative to their own author's baseline (`2.362x` vs `0.847x`)** and **higher shareability (`reposts` ~6.1× higher)**, with a modest lean toward **`video` and visual media** over `text only`.

---

## 3. Practical, Evidence-Based Recommendations

> **Context & Caveat:** These recommendations are written for the fictional assumed team *PulseMedia Digital* **(Assumed)**. Every recommendation below is based on **observational associations, NOT causal proof**, and applies strictly to comparisons among already-successful posts (≥ 501 likes).

1. **Prioritise visual formats (`video`, `photo`, `mixed photo+video`) over `text only` — but don't expect format alone to guarantee virality.**  
   - *Evidence (associational):* Among reliable groups (`n ≥ 100`), `video` (`2,217` raw median; `31.32%` Top 25% rate; `1.059x` author ratio) and `mixed photo+video` (`1.087x` author ratio) slightly outperform `photo` (`0.972x`) and beat `text only` in raw terms (`1,305`; `8.28%` Top 25% rate). However, the author-normalized effect size is negligible (`ε² = 0.0067`).  
   - *Action:* Use `video` or `photo` as default formats for high-effort campaigns, and reserve `text only` for quick updates where production cost matters.

2. **Measure team performance with author-normalized metrics, not raw likes alone.**  
   - *Evidence (associational):* Raw medians heavily reflect account size (`author_median_eng` spans `736` to `55,489.5`), causing `other` to jump from `#2` raw (`3,214.5`) to dead last (`0.775x`) and creating illusory hashtag/time penalties. Top 25% posts strongly outperform their own baseline (`2.362x` vs `0.847x`, `r = 0.5791`).  
   - *Action:* Benchmark each page or creator against its **own rolling median** (e.g., 30-day median engagement or `engagement / followers` when follower data is available) instead of comparing raw totals across unequal accounts.

3. **Do NOT waste time chasing "magic posting hours" or weekdays based on this dataset.**  
   - *Evidence (associational):* After author normalization, both `time_of_day` (`p = 0.1727`, `ε² = 0.0002`) and `weekday` (`p = 0.1238`, `ε² = 0.0004`) are **statistically non-significant**, and the source timezone is unverified.  
   - *Action:* Maintain a consistent publishing cadence aligned with your *own* audience analytics (local timezone). If you run internal tests, test `video × Morning` / `video × Afternoon` (your own peak active hours) via controlled A/B scheduling rather than copying generic "best time" charts.

4. **Treat hashtags as optional discovery metadata — not a proven growth lever or penalty.**  
   - *Evidence (associational):* Although raw medians appear lower with hashtags (`1,338.5` vs `2,052`), **the difference vanishes after author normalization (`0.964x` vs `1.000x`, `p = 0.242`)**. Furthermore, `98.16%` of posts use zero hashtags (`n = 432` with hashtags; only `25` have `2+`).  
   - *Action:* Use 1–2 relevant hashtags when helpful for topic categorization or campaigns, but do not blame hashtags for low engagement or assume adding more hashtags boosts reach.

5. **Design posts for shareability (reposts) and concise captions — then validate with controlled experiments.**  
   - *Evidence (associational):* Top 25% posts show **`6.1×` higher median reposts** (`1,405.5` vs `230`) and slightly shorter captions (`26` vs `36` chars; negligible `r = 0.085`).  
   - *Action:* Focus creative effort on **why a viewer would repost** (utility, humour, emotion, clarity) rather than caption length alone. Track `repost rate` as a secondary KPI alongside `eng_ratio_author`.

---

## 4. Limitations (Honest Assessment)

1. **Popular-Posts Selection Bias (≥ 501 likes floor):** Every post in this dataset already has at least `501` likes (`min = 501`, `max = 454,068`). Low-performing posts are completely absent. Findings explain what separates *popular* posts from *even more popular* posts — **not** what makes a post go from `0` to `501` likes.
2. **Missing Follower Counts & Large Author Size Gap:** Follower/subscriber counts are unavailable. Posts per author range from **`2` to `500`**, and author median engagement spans **`736` to `55,489.5`** (~75× gap). Author normalization reduces this confounding, but cannot replace true `engagement / followers` or `engagement / reach` rates.
3. **Strong Year Skew (2024 Dominance):** Although timestamps span `2011-11-07` to `2024-12-06`, **`22,661` of `23,453` posts (`96.6%`) are from 2024**. Findings mostly reflect a single year's platform algorithm and audience behaviour.
4. **Unverified Timezone:** Timestamps were parsed with `tz = "UTC"` purely as a safe technical container. Original source documentation does not verify whether timestamps reflect UTC, Moscow time (MSK), or another timezone—so exact clock-hour recommendations cannot be made safely.
5. **Observational Data (Association ≠ Causation):** This is a retrospective observational dataset, not a randomized A/B experiment. Confounders such as post topic, visual quality, creator fame, paid promotion, and algorithmic boosts are unobserved.
6. **Tiny Hashtag & Small Content-Type Samples:** Only **`1.84%` (`n = 432`)** of posts contain any hashtag, and only **`25` posts (`0.11%`)** contain `2+` hashtags (`2`: n=20, `3`: n=4, `4`: n=1). Content-type groups **`link` (`n = 99`)** and **`other` (`n = 136`)** are also small—all `8` `link`/`other` × `time_of_day` cells have `n < 100`.
7. **Platform-Specific Context (VK / VKontakte):** All data comes from VKontakte (Russian-language public communities). Platform algorithms, hashtag culture, and audience habits differ on Instagram, YouTube, X, and LinkedIn; findings may not transfer directly.
8. **Data Licence ("Unknown" on Kaggle):** Because the Kaggle dataset licence is listed as **Unknown**, redistribution rights are unclear. Raw and cleaned CSV files (`data/*.csv`) **must NOT be uploaded to GitHub** (share only R scripts, aggregated summaries, visualisations, and the Kaggle link).

---

## 5. Future Scope

1. **Collect full-funnel data including low-engagement posts** (`0–500` likes) to test what truly separates viral hits from ordinary posts.
2. **Capture follower counts and impressions/views** so engagement can be measured as true `engagement rate = engagement / reach` (or `/ followers`).
3. **Verify timestamp timezone** at collection time (storing explicit UTC offset and local audience timezone).
4. **Analyse post content & semantics (NLP)** — topic modelling, sentiment, hook phrases, and language features—since metadata alone (`content_type`, `hashtag`, `time`) leaves most within-author variance unexplained.
5. **Run controlled A/B experiments** within the *same* account (e.g., matching topic/format across posting slots or hashtag vs no-hashtag pairs) to test causality.
6. **Extend cross-platform** to Instagram, YouTube, X, or LinkedIn for comparison.

---

## 6. References

1. NooruzbekT. *VK Social Media Posts Metadata* (*VK Filtered Social Posts with Engagement Metadata*). Kaggle. Licence: Unknown. Available at: https://www.kaggle.com/datasets/nooruzbekt/vk-social-media-posts-metadata
2. Tomczak, M., & Tomczak, E. (2014). *The need to report effect size estimates revisited. An overview of some recommended measures of effect size.* Trends in Sport Sciences, 1(21), 19–25.
3. Wickham, H. *ggplot2: Elegant Graphics for Data Analysis* (3rd ed.). Available at: https://ggplot2-book.org/
4. Wickham, H., Çetinkaya-Rundel, M., & Grolemund, G. *R for Data Science* (2nd ed.). Available at: https://r4ds.hadley.nz/
5. R Core Team. *The R Project for Statistical Computing.* Available at: https://www.r-project.org/
6. Posit / Tidyverse Team. *Tidyverse: R Packages for Data Science.* Available at: https://www.tidyverse.org/
