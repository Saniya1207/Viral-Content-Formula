<div align="center">

# 📊 The Viral Content Formula

**What characteristics are common among highly engaging social media posts?**  
*A reproducible college Data Science research project built exclusively in **R***

![Language](https://img.shields.io/badge/Language-R%204.6-276DC3?style=flat-square&logo=r&logoColor=white)
![Stack](https://img.shields.io/badge/Stack-tidyverse%20%7C%20ggplot2%20%7C%20scales-4C78A8?style=flat-square)
![Dataset](https://img.shields.io/badge/Posts-23%2C453%20%7C%2090%20Authors-009E73?style=flat-square)
![Charts](https://img.shields.io/badge/Visuals-6%20Charts%20(300%20dpi%2C%2016%3A9)-E69F00?style=flat-square)
![Licence](https://img.shields.io/badge/Data%20Licence-Unknown%20(Not%20Uploaded)-D55E00?style=flat-square)

</div>

---

> ⚠️ **Important Data Licence Warning:**  
> The Kaggle dataset ([VK Filtered Social Posts with Engagement Metadata](https://www.kaggle.com/datasets/nooruzbekt/vk-social-media-posts-metadata)) lists an **Unknown** / unspecified licence. **Do NOT upload `data/*.csv` or `data/*.zip` to GitHub.** A `.gitignore` file is already configured to exclude raw and cleaned data files. Share only code, aggregated tables, visualisations, and reports.

---

## 📑 Table of Contents

- [Project Overview](#-project-overview)
- [Headline Finding](#-headline-finding)
- [Dataset Snapshot](#-dataset-snapshot)
- [Visual Findings & Explanations (All 6 Graphs)](#-visual-findings--explanations-all-6-graphs)
  - [RQ1 — Content Type vs Engagement](#1-rq1--which-content-type-has-the-highest-engagement)
  - [RQ2 — Hashtags (Raw vs Author-Normalized)](#2-rq2--do-posts-with-hashtags-perform-differently)
  - [RQ3 — Posting Time (Time of Day & Weekday)](#3-rq3--which-time-of-day-and-weekday-perform-best)
  - [RQ4 — Content Type × Time of Day Heatmap](#4-rq4--which-content-type--time-combination-performs-best)
  - [RQ5 — What Top 25% Posts Have in Common](#5-rq5--what-do-the-top-25-posts-have-in-common)
  - [Bonus — Why Author-Normalization Matters](#6-bonus--raw-engagement-vs-author-normalized-ratio)
- [Summary Table (All 5 Research Questions)](#-summary-table-all-5-research-questions)
- [Practical Recommendations](#-practical-recommendations)
- [Honest Limitations](#-honest-limitations)
- [Pipeline Architecture & Folder Structure](#-pipeline-architecture--folder-structure)
- [How to Run (Fresh RStudio)](#-how-to-run-fresh-rstudio)
- [Team Members](#-team-members)
- [References](#-references)

---

## 🎯 Project Overview

Social media teams often rely on guesswork when choosing **what format to post**, **whether to add hashtags**, and **when to schedule posts**. Using the fictional assumed context of *PulseMedia Digital* **(Assumed)**, this project analyses **23,453 popular public VK (VKontakte) posts** to answer five locked research questions:

| # | Research Question | Primary Statistical Method |
| :---: | :--- | :--- |
| **RQ1** | Which content type has the highest engagement? | Kruskal-Wallis + `ε²`, Pairwise Wilcoxon (BH) |
| **RQ2** | Do posts with hashtags perform differently, and does the number matter? | Wilcoxon rank-sum + exact `r`, Spearman `ρ` |
| **RQ3** | Which time of day and weekday perform best? | Kruskal-Wallis + `ε²`, Pairwise Wilcoxon (BH) |
| **RQ4** | Which content type + time combination performs best? | Kruskal-Wallis + `ε²` (reliable `n ≥ 100` combos only) |
| **RQ5** | What do the top 25% posts have in common? | Chi-square + Cramér's `V`, Wilcoxon (`text_length`) |

> **Core Analytical Principles:**  
> - **Median & IQR** (not Mean/SD) because engagement is heavily right-skewed.  
> - **Non-parametric tests + effect sizes** (not just `p`-values, which look tiny at `N = 23,453`).  
> - **Author-normalization** (`eng_ratio_author = engagement / author_median_eng`) to account for missing follower counts.  
> - **Small-group guardrails** (`n < 100` flagged, never crowned as winners).  
> - **Association ≠ causation** — observational data cannot prove cause and effect.

---

## 💡 Headline Finding

> Across **23,453 already-popular VK posts** (every post has ≥ 501 likes) from **90 authors**, **author-level baseline differences explain most raw engagement gaps**. Once each post is compared against its own author's typical median (`eng_ratio_author`):
> - **Hashtags (RQ2):** raw gap disappears completely (**`p = 0.242`**, negligible `r = 0.0076`).
> - **Posting time (RQ3):** time-of-day (**`p = 0.1727`**) and weekday (**`p = 0.1238`**) differences disappear completely.
> - **Content type (RQ1):** effect shrinks from **small** (`ε² = 0.0259`) to **negligible** (`ε² = 0.0067`).

---

## 📦 Dataset Snapshot

| Metric | Verified Value | Notes |
| :--- | :--- | :--- |
| **Source** | [Kaggle — VK Social Media Posts Metadata](https://www.kaggle.com/datasets/nooruzbekt/vk-social-media-posts-metadata) | By `NooruzbekT` (Licence: **Unknown**) |
| **Raw CSVs** | `23,453` rows × `12` columns | Both archive CSVs verified byte-for-byte identical via MD5 |
| **English Cleaned CSV** | `23,453` rows × `20` columns | **`0` Cyrillic characters** (`data/vk_posts_cleaned_english.csv`) |
| **Unique Posts / Authors** | `23,453` `post_link`s / `90` `author_id`s | `16` `post_id`s repeat across different authors (`post_link` = unique key) |
| **Missing Values** | `6,906` `NA` in `Text` | Valid media-only posts without captions — **kept** (`0` rows deleted) |
| **Date Range** | `2011-11-07` to `2024-12-06` | **`96.6%`** (`22,661`) from 2024; **original timezone unverified** |
| **Likes Floor** | Min **`501`**, Max **`454,068`** | Filtered set of popular posts only |
| **Engagement (`L+C+R`)** | Median **`2,037`** (IQR `2,990`, Max `496,615`) | Top 25% cutoff: **`≥ 4,146`** (`5,864` posts) |
| **Author Median Spread** | Min **`736`**, Max **`55,489.5`** | Posts per author range from `2` to `500` (median `258`) |
| **Hashtag Usage** | `432` posts (**`1.84%`**) | `23,021` (`98.16%`) have `0` hashtags; only `25` have `2+` |

---

## 📈 Visual Findings & Explanations (All 6 Graphs)

All visualisations were generated in R (`ggplot2` + `scales`) directly from `data/vk_posts_cleaned_english.csv` and `findings/tables/*.csv` at **300 dpi, 16:9 widescreen (`12 × 6.75 in`)** with colorblind-safe colours.

---

### 1. RQ1 — Which content type has the highest engagement?

![RQ1 Content Type vs Engagement](visualisations/01_rq1_content_type_engagement.png)

- **What this chart shows:** Distribution of raw engagement (`likes + comments + reposts`) across all 6 grouped content types, ordered by median. Because viral outliers reach **`496,615`**, the y-axis uses a **`log10` scale** so every box, median, and IQR is clearly visible.
- **Exact stats:** Kruskal-Wallis raw `H = 607.28, df = 5, p = 5.41e-129`, **`ε² = 0.0259` (small effect)**.
  - Among **reliable groups (`n ≥ 100`)**: `video` (`2,217`, `n = 6,632`) and `photo` (`2,122`, `n = 13,302`) lead over `mixed photo+video` (`1,813`, `n = 1,907`) and `text only` (`1,305`, `n = 1,377`).
  - `other` (`3,214.5`, `n = 136`) sits high in raw terms, but **drops to dead last (`0.775x`)** after author-normalization (see Graph 6!).
- **Why `link` is grey:** `link` has only **`n = 99` posts (`0.42%`)**. Small groups can show high medians from a few lucky outliers, so it is shaded grey and **never declared a winner**.

---

### 2. RQ2 — Do posts with hashtags perform differently?

![RQ2 Hashtags Raw vs Author-Normalized](visualisations/02_rq2_hashtags_engagement.png)

- **What this chart shows:** Side-by-side comparison of **No Hashtag (`n = 23,021`, `98.16%`)** vs **Has Hashtag (`n = 432`, `1.84%`)** on two scales:
  - **Panel A (Raw Engagement, `log10`):** Hashtagged posts appear noticeably lower (`1,338.5` vs `2,052`, `p = 8.355e-21`, though effect size is still negligible: `r = 0.0611`).
  - **Panel B (Author-Normalized Ratio):** Once divided by each post's own author median (dashed **`1.0x`** line), **the gap vanishes completely** (`0.964x` vs `1.000x`, **`p = 0.242` — not significant**, `r = 0.0076`).
- **Hashtag count check:** Spearman correlation with `hashtag_count` is also non-significant after author-normalization (`ρ = -0.0076, p = 0.2423`), and only **`25` posts** contain `2+` hashtags (`2`: 20, `3`: 4, `4`: 1).
- **Key takeaway:** This dataset provides **no credible evidence** of either a hashtag boost or a hashtag penalty.

---

### 3. RQ3 — Which time of day and weekday perform best?

![RQ3 Posting Time — Time of Day and Weekday](visualisations/03_rq3_posting_time.png)

- **What this chart shows:** Two-panel comparison of **median raw engagement** across **Time of Day** (`Morning`, `Afternoon`, `Evening`, `Night`) and **Weekday** (`Mon`–`Sun`), with exact post counts (`n`) and the overall median dashed line (`2,037`).
- **Exact stats:**
  - **Time of Day:** Raw `Afternoon` (`2,243.5`) leads slightly over `Morning` (`2,024`), `Night` (`1,904.5`), and `Evening` (`1,829`), but the effect is negligible (`ε² = 0.0057`). After author-normalization: **`H = 4.99, p = 0.1727` (not significant, `ε² = 0.0002`)**.
  - **Weekday:** Raw `Fri` (`2,156.5`) to `Sun` (`1,903.5`), negligible (`ε² = 0.0009`). After author-normalization: **`H = 10.02, p = 0.1238` (not significant, `ε² = 0.0004`)**.
- **Critical caveat:** **Original timezone is unverified.** Timestamps were parsed with `tz = "UTC"` purely as a technical container — do not prescribe fixed clock-hour posting rules from this chart.

---

### 4. RQ4 — Which content type + time combination performs best?

![RQ4 Content Type x Time of Day Heatmap](visualisations/04_rq4_content_time_heatmap.png)

- **What this chart shows:** A heatmap crossing **6 content types × 4 times of day**. Colour intensity represents **median raw engagement**, with exact median and post count (`n`) printed inside every tile.
- **Reliable combos (`n ≥ 100`, 16 coloured tiles):**
  1. **`video × Afternoon`:** `2,466` (`n = 2,415`, Top 25% rate `35.69%`, author ratio `1.064x`)
  2. **`photo × Afternoon`:** `2,345` (`n = 4,783`, Top 25% rate `26.41%`, author ratio `0.960x`)
  3. **`video × Morning`:** `2,335` (`n = 2,110`, Top 25% rate `32.37%`, author ratio `1.098x`)
- **Lowest reliable combo:** `text only × Evening` (`1,125`, `n = 203`, Top 25% rate `6.4%`).
- **Why 8 tiles are muted grey (`#E5E7EB`):** Every `link` and `other` combination has **`n < 100`** (e.g. `other × Afternoon` has only `n = 40`). Greying them out prevents viewers from mistaking tiny noisy samples for winning strategies.
- **Author-normalized check:** Across the 16 reliable combos, Kruskal-Wallis drops from **`ε² = 0.0326` (small)** raw to **`ε² = 0.0070` (negligible)** author-normalized.

---

### 5. RQ5 — What do the top 25% posts have in common?

![RQ5 Top 25% Share by Content Type](visualisations/05_rq5_top25_profile.png)

- **What this chart shows:** Percentage of posts in each content type that reach the **Top 25% tier (`engagement ≥ 4,146`, `n = 5,864`)**, compared against the dataset-wide **`25%` baseline** (orange dashed line).
- **Non-circular findings only:** *(Metrics that mathematically define `engagement` and `top25` — `likes`, `comments`, `reposts`, and `eng_ratio_author` — are intentionally excluded from findings to avoid circular reasoning.)*
  - **`content_type` (Chi-square):** `χ² = 407.30, df = 5, p = 7.93e-86`, **`Cramér's V = 0.1318` (small effect)**. Among reliable groups (`n ≥ 100`), **`video` (`31.32%`)** exceeds baseline and makes up **`35.42%`** of Top 25% posts, while **`text only` (`8.28%`)** falls far below baseline.
  - **Other non-circular metadata features are negligible:** `time_of_day` (`V = 0.056`), `has_hashtag` (`V = 0.0385`), `weekday` (`V = 0.0234`), and `text_length` (`26` vs `36` chars, Wilcoxon `r = 0.085`).
- **Small-group note:** `link` (`n = 99`, `41.41%`) is shaded grey so it is not generalized as a reliable winner.

---

### 6. Bonus — Raw Engagement vs Author-Normalized Ratio

![Bonus Raw vs Author-Normalized Comparison](visualisations/06_bonus_raw_vs_author_normalized.png)

- **What this chart shows:** A two-panel diverging lollipop chart centered at **`1.0x`** (an author's own typical post). It visually demonstrates **the single most important Data Science lesson in this project**:
  - **Panel A (Content Type):** `other` flips from **#2 highest raw** (`3,214.5`) to **dead last (`0.775x`)** inside its own authors! Meanwhile, `text only` recovers from last raw (`1,305`) to right near baseline (**`1.014x`**), and `mixed photo+video` (`1.087x`) & `video` (`1.059x`) sit only modestly above `1.0x`.
  - **Panel B (Time of Day):** Every single time window sits almost identically at **`1.00x`** (`0.997x` to `1.019x`, **`p = 0.1727`**).
- **Why this matters:** Without author-normalization, a team could easily draw misleading conclusions from raw medians when follower counts are missing.

---

## 📋 Summary Table (All 5 Research Questions)

| RQ | Variable | Raw Result | Author-Normalized Result | Practical Verdict |
| :---: | :--- | :--- | :--- | :--- |
| **RQ1** | `content_type` | KW `H=607.28`, `ε²=0.0259` (**small**) | KW `H=156.99`, `ε²=0.0067` (**negligible**) | Modest lean to `video` / visual over `text only` |
| **RQ2** | `has_hashtag` / count | `W=6.28M`, `p=8.36e-21`, `r=0.0611` (**negligible**) | `W=5.14M`, **`p=0.242` (n.s.)**, `r=0.0076` | **No evidence** of boost or penalty |
| **RQ3** | `time_of_day` / `weekday` | `ε²=0.0057` / `0.0009` (**negligible**) | **`p=0.1727` / `0.1238` (both n.s.)** | No reliable "golden hour" (+ tz unverified) |
| **RQ4** | `content × time` (`n≥100`) | KW `H=757.98`, `ε²=0.0326` (**small**) | KW `H=163.14`, `ε²=0.0070` (**negligible**) | `video × Afternoon/Morning` lead raw only |
| **RQ5** | `top25` vs metadata | `content_type` `V=0.1318` (**small**) | — *(non-circular features only)* | `video` over-indexes (`31.3%`); others negligible |

---

## ✅ Practical Recommendations

*(Framed for the assumed organisation *PulseMedia Digital* **(Assumed)**. Every point is **associational, not causal**.)*

1. **Prioritise visual formats (`video`, `photo`, `mixed photo+video`) over `text only`**, while keeping expectations realistic — `video` (`31.32%` Top 25% rate) and `mixed photo+video` (`1.087x` author ratio) show modest advantages, but format alone does not guarantee virality.
2. **Benchmark posts against your own account's rolling median** (`eng_ratio_author`) instead of comparing raw totals across unequal pages (`author_median_eng` spans `736` to `55,489.5`).
3. **Stop chasing "magic posting hours" or weekdays from generic datasets** — after author-normalization both are non-significant (`p > 0.12`) and the timezone is unverified. Use your own audience analytics instead.
4. **Treat hashtags as optional discovery metadata**, not a growth lever or penalty (`1.84%` usage; `p = 0.242` author-normalized).
5. **Test concise captions and content substance with controlled A/B experiments** — caption length shows only a negligible difference (`26` vs `36` chars, `r = 0.085`), so hooks, topic relevance, and visual quality likely matter more than metadata rules.

---

## ⚠️ Honest Limitations

1. **Popular-posts selection bias (`≥ 501` likes floor):** Low-performing posts are missing from the dataset.
2. **Missing follower counts & author inequality:** `90` authors span `2` to `500` posts and `736` to `55,489.5` median engagement.
3. **Extreme year skew:** **`96.6%`** (`22,661 / 23,453`) of posts are from **2024**.
4. **Unverified timezone:** Original timestamp timezone is not documented.
5. **Association ≠ causation:** Observational data cannot prove causal effects.
6. **Small subgroups:** Only `432` (`1.84%`) posts have hashtags (`25` with `2+`); `link` (`n = 99`) and `other` (`n = 136`) are small.
7. **Single-platform context:** VK audience/algorithm habits may differ from Instagram, YouTube, X, or LinkedIn.
8. **Unknown Kaggle licence:** Raw and cleaned CSVs must NOT be uploaded to GitHub.

---

## 🔄 Pipeline Architecture & Folder Structure

```text
data/vk_social_posts_dataset.csv
   │
   ▼  [1/4] R/02_cleaning.R          (Audit, date parse, Time of Day English, 42 -> 6 content types)
data/vk_posts_cleaned.csv
   │
   ▼  [2/4] R/05_english_export.R    ("Нет" -> None, 114 hashtags -> English, 0 Cyrillic verified)
data/vk_posts_cleaned_english.csv
   │
   ├──▶ [3/4] R/03_analysis.R        (Author-normalization, non-parametric tests -> 16 CSV tables)
   │
   └──▶ [4/4] R/04_visualisations.R  (6 ggplot2 PNGs, 300 dpi, 16:9 -> visualisations/)
```

```text
Viral-Content-Formula/
├── README.md                        # This aesthetic visual guide
├── .gitignore                       # Blocks data/*.csv & data/*.zip (Unknown licence)
├── data/                            # Local only — NOT uploaded to GitHub
├── R/
│   ├── 01_research_notes.md         # Stage 1: Research framing, 5 RQs, rules
│   ├── 02_cleaning.R                # Stage 2: Cleaning, mapping, features
│   ├── 05_english_export.R          # English-only export (0 Cyrillic characters)
│   ├── 03_analysis.R                # Stage 3: Statistics & hypothesis tests
│   ├── 04_visualisations.R          # Stage 4: 6 publication-quality ggplot2 PNGs
│   └── analysis.R                   # Master script running 02 -> 05 -> 03 -> 04
├── visualisations/                  # 6 PNG charts (300 dpi, 16:9)
├── presentation/                    # Intentionally left empty
└── findings/
    ├── cleaning_log.csv             # Row-count audit trail (0 rows deleted)
    ├── content_type_mapping.csv     # Complete 42 raw -> 6 grouped mapping
    ├── hashtag_mapping_en.csv       # "Нет" -> None + all 114 hashtag translations
    ├── tables/                      # 16 verified CSV result tables
    ├── recommendations.md           # Stage 5: Findings, 5 recs, 8 limitations, refs
    ├── work_report.md               # Complete project report + 15 viva Q&As
    ├── member_hanzala.md            # Hinglish guide + 5 viva Q&As
    ├── member_aniket.md             # Hinglish guide + 5 viva Q&As
    ├── member_saniya.md             # Hinglish guide + 5 viva Q&As
    ├── member_sainath.md            # Hinglish guide + 5 viva Q&As
    └── member_shreya.md             # Hinglish guide + 5 viva Q&As
```

---

## 🚀 How to Run (Fresh RStudio)

1. Download the dataset from [Kaggle](https://www.kaggle.com/datasets/nooruzbekt/vk-social-media-posts-metadata) and place `vk_social_posts_dataset.csv` inside `data/`.
2. Open RStudio with working directory set to `Viral-Content-Formula/`.
3. Install the only two required packages (first time only):
   ```r
   install.packages(c("tidyverse", "scales"))
   ```
4. Run the full pipeline top to bottom:
   ```r
   source("R/analysis.R")
   ```
   Or from the terminal inside `Viral-Content-Formula/`:
   ```bash
   Rscript R/analysis.R
   ```

---

## 👥 Team Members

| Stage | Member | Role | Main Output |
| :---: | :--- | :--- | :--- |
| **1** | **Hanzala Dhukka (721)** | Research & Business Analyst | [R/01_research_notes.md](R/01_research_notes.md) · [Member Guide](findings/member_hanzala.md) |
| **2** | **Aniket Dubey (722)** | Data Collection & Quality | [R/02_cleaning.R](R/02_cleaning.R) · [R/05_english_export.R](R/05_english_export.R) · [Member Guide](findings/member_aniket.md) |
| **3** | **Saniya Farooqui (723)** | Data Analyst | [R/03_analysis.R](R/03_analysis.R) · `findings/tables/*.csv` · [Member Guide](findings/member_saniya.md) |
| **4** | **Sainath Gadakh (724)** | Data Visualisation | [R/04_visualisations.R](R/04_visualisations.R) · `visualisations/*.png` · [Member Guide](findings/member_sainath.md) |
| **5** | **Shreya Gade (725)** | Insights Consultant | [findings/recommendations.md](findings/recommendations.md) · [Member Guide](findings/member_shreya.md) |

---

## 📚 References

1. NooruzbekT. *VK Filtered Social Posts with Engagement Metadata.* Kaggle (Licence: Unknown). https://www.kaggle.com/datasets/nooruzbekt/vk-social-media-posts-metadata
2. Tomczak, M., & Tomczak, E. (2014). *The need to report effect size estimates revisited. An overview of some recommended measures of effect size.* Trends in Sport Sciences, 1(21), 19–25.
3. Wickham, H. *ggplot2: Elegant Graphics for Data Analysis* (3rd ed.). https://ggplot2-book.org/
4. Wickham, H., Çetinkaya-Rundel, M., & Grolemund, G. *R for Data Science* (2nd ed.). https://r4ds.hadley.nz/
5. R Core Team. *The R Project for Statistical Computing.* https://www.r-project.org/
6. Posit / Tidyverse Team. *Tidyverse: R Packages for Data Science.* https://www.tidyverse.org/

---

<div align="center">
<sub>Built cleanly in <b>R</b> · Zero fabricated numbers · Verified reproducible pipeline · Read full report in <a href="findings/work_report.md">findings/work_report.md</a></sub>
</div>
