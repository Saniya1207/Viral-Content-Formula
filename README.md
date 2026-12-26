# The Viral Content Formula

A college Data Science research project (**R only**) studying what characteristics are common among highly engaging social media posts — focusing on **content type**, **hashtags**, and **posting time** — using the VK Filtered Social Posts dataset.

> **Important Licence Warning:**  
> The Kaggle dataset page ([vk-social-media-posts-metadata](https://www.kaggle.com/datasets/nooruzbekt/vk-social-media-posts-metadata)) lists an **Unknown** / unspecified licence. **Do NOT upload `data/*.csv` or `data/*.zip` to GitHub.** A `.gitignore` file is already included to block data files from being committed.

## Folder Structure

```text
Viral-Content-Formula/
  README.md
  .gitignore
  data/                          # Original CSVs + cleaned CSV (local only — NOT for GitHub)
  R/
    01_research_notes.md         # Stage 1: Hanzala (Assumed org, problem, objectives, RQs)
    02_cleaning.R                # Stage 2: Aniket (Data audit, cleaning, mapping, features)
    05_english_export.R          # English export (114 hashtags + "Нет" -> None, 0 Cyrillic)
    03_analysis.R                # Stage 3: Saniya (Stats & tests on vk_posts_cleaned_english.csv)
    04_visualisations.R          # Stage 4: Sainath (6 ggplot2 PNGs on vk_posts_cleaned_english.csv)
    analysis.R                   # Master script running 02 -> 05_english_export -> 03 -> 04
  visualisations/                # 6 PNG charts (RQ1–RQ5 + bonus author-normalization plot)
  presentation/                  # Intentionally left empty
  findings/
    cleaning_log.csv
    content_type_mapping.csv
    tables/                      # 16 verified CSV result tables
    recommendations.md           # Stage 5: Shreya (Findings, recommendations, limitations, refs)
    work_report.md               # Complete end-to-end project report + 15 viva Q&As
    member_hanzala.md            # Hinglish member guide + 5 viva Q&As
    member_aniket.md             # Hinglish member guide + 5 viva Q&As
    member_saniya.md             # Hinglish member guide + 5 viva Q&As
    member_sainath.md            # Hinglish member guide + 5 viva Q&As
    member_shreya.md             # Hinglish member guide + 5 viva Q&As
```

## How to Run (Fresh RStudio)

1. Download the dataset from [Kaggle](https://www.kaggle.com/datasets/nooruzbekt/vk-social-media-posts-metadata) and place `vk_social_posts_dataset.csv` inside `data/`. (If keeping both CSVs from the archive, `02_cleaning.R` verifies they are byte-for-byte identical via MD5.)
2. Open RStudio and set the working directory to the `Viral-Content-Formula/` folder (or open/create an RStudio Project here).
3. Install the two required packages (first time only):
   ```r
   install.packages(c("tidyverse", "scales"))
   ```
4. Run the entire pipeline top to bottom:
   ```r
   source("R/analysis.R")
   ```
   Or run from a terminal inside `Viral-Content-Formula/`:
   ```bash
   Rscript R/analysis.R
   ```

## Headline Finding

Across **23,453 popular VK posts** (all with ≥ 501 likes) from **90 authors**, **author size strongly confounds raw engagement**. Once each post is compared against its own author's median engagement (`eng_ratio_author`):
- The raw hashtag gap disappears completely (`p = 0.242`, negligible `r = 0.0076`).
- Time-of-day (`p = 0.1727`) and weekday (`p = 0.1238`) differences disappear completely.
- Content type shrinks from a **small** raw effect (`ε² = 0.0259`) to a **negligible** author-normalized effect (`ε² = 0.0067`).

**Association is not causation.** See [findings/work_report.md](findings/work_report.md) for the complete report, tables, graph explanations, recommendations, limitations, and 15 viva Q&As.

## Team Roles

| Stage | Member | Role | Main Output |
| :--- | :--- | :--- | :--- |
| 1 | Hanzala Dhukka (721) | Research & Business Analyst | `R/01_research_notes.md` |
| 2 | Aniket Dubey (722) | Data Collection & Quality | `R/02_cleaning.R`, `data/vk_posts_cleaned.csv` |
| 3 | Saniya Farooqui (723) | Data Analyst | `R/03_analysis.R`, `findings/tables/*.csv` |
| 4 | Sainath Gadakh (724) | Data Visualisation | `R/04_visualisations.R`, `visualisations/*.png` |
| 5 | Shreya Gade (725) | Insights Consultant | `findings/recommendations.md` |
