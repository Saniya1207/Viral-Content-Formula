# The Viral Content Formula — Research Notes & Project Framing

**Stage:** 1 of 5 (Research & Business Analysis)  
**Author:** Hanzala (Research & Business Analyst)  
**Language / Tool Stack:** R only  
**Project Folder:** `Viral-Content-Formula/`

---

## 1. Project Title & Overview

**Title:** *The Viral Content Formula: Analysing Engagement Drivers in High-Performing VK Social Media Posts*

This is a college Data Science research project conducted exclusively in **R**. The goal is to examine historical metadata from public VKontakte (VK) social media posts and identify practical, data-backed patterns associated with higher engagement—specifically looking at **content type**, **hashtag usage**, and **posting schedule (time of day & weekday)**.

Because this is an academic project designed to be clear, reproducible, and beginner-friendly, all findings focus on descriptive statistics, clear visualisations, and appropriate non-parametric hypothesis tests rather than overclaiming causation.

---

## 2. Organisation Background (Assumed)

> **Important Note:** The organisation context below is **(Assumed)** — it is a fictional academic framing created to give the analysis a realistic business direction. It is **not** a real client or commissioned project.

- **Assumed Organisation:** A digital media / social media content team (e.g., *PulseMedia Digital* **(Assumed)** — or a college/brand social media content team) that manages community pages and publishes daily posts across social platforms.
- **Business Context (Assumed):** The team currently relies mostly on intuition and guesswork when deciding:
  - what format to publish (photo, video, text, link, etc.),
  - whether to add hashtags and how many to use, and
  - what day and hour to schedule posts.
- **Goal for the Team (Assumed):** Use historical metadata from public VK community posts as a benchmark study to create data-informed content guidelines that improve audience engagement.

---

## 3. Problem Statement

Social media teams regularly publish content without clear, evidence-based guidelines on what makes a post stand out. While engagement metrics (such as likes, comments, reposts, and views) are easily recorded, raw totals can be misleading because engagement is heavily skewed and varies across accounts of different sizes.

**Problem Statement:**  
*What observable characteristics—specifically **content type**, **hashtag presence and count**, and **posting time (hour/time-of-day and weekday)**—are most commonly associated with higher engagement among high-performing VK social media posts?*

---

## 4. Project Objectives

The project aims to achieve the following clear, measurable, beginner-friendly academic objectives:

1. **Audit & Prepare the Data (Stage 2):** Load, inspect, clean, and document the VK posts metadata in R, verifying exact row counts, column types, missing values, duplicates, and available engagement/timestamp fields.
2. **Define Fair Engagement Metrics:** Measure engagement clearly using robust summary statistics (median and IQR) and include an **author-normalized comparison** (e.g., comparing each post against its own author/community's typical baseline) because **follower counts are missing** and **every post in the dataset already has ≥ 501 likes**.
3. **Evaluate Content Types (RQ1):** Compare engagement distributions across available content types (e.g., photo, video, text, etc., as verified in the data).
4. **Assess Hashtag Impact (RQ2):** Test whether posts with hashtags differ in engagement from posts without hashtags, and examine whether the **number of hashtags** matters.
5. **Identify Optimal Posting Windows (RQ3):** Compare engagement across times of day and days of the week.
6. **Test Content × Time Interactions (RQ4):** Explore which **content type + posting time** combinations show the strongest typical engagement.
7. **Profile Top Performers (RQ5):** Characterise the **top 25% of posts** (upper quartile by engagement) to see what features they share compared with the remaining 75%.
8. **Communicate Actionable Insights Honestly:** Present clear visualisations, statistical test results with effect sizes, practical recommendations, and explicit limitations in a reproducible R workflow and presentation.

---

## 5. Research Questions (Exact Project Scope)

All downstream R scripts, charts, tables, and conclusions must directly answer these 5 Research Questions:

1. **RQ1:** Which content type has the highest engagement?
2. **RQ2:** Do posts with hashtags perform differently, and does the number matter?
3. **RQ3:** Which time of day and weekday perform best?
4. **RQ4:** Which content type + time combination performs best?
5. **RQ5:** What do the top 25% posts have in common?

---

## 6. Key Concepts & Methodological Notes for the Team

These rules should guide Stage 2 (Cleaning), Stage 3 (EDA & Visualisation), Stage 4 (Statistical Testing), and Stage 5 (Reporting & Presentation):

- **Skewed Engagement → Use Median & IQR (not just Mean & SD):**  
  Social media likes, comments, shares, and views are almost always heavily right-skewed (a few viral posts pull the average up sharply). Report **median** and **interquartile range (IQR)** as the primary measures of typical performance and spread. Means may be shown only as secondary context.
- **Non-Parametric Statistical Tests:**  
  Because engagement data is typically non-normal and skewed, prefer non-parametric tests:
  - **Wilcoxon rank-sum test (Mann-Whitney U):** Comparing 2 groups (e.g., hashtags vs. no hashtags, top 25% vs. bottom 75%).
  - **Kruskal-Wallis test:** Comparing 3 or more groups (e.g., multiple content types, weekdays, time-of-day buckets), followed by pairwise post-hoc comparisons with multiple-testing adjustment (e.g., Dunn/BH) if significant.
  - **Chi-square test of independence (or Fisher's exact test if counts are small):** Comparing categorical variables (e.g., whether a content type or hashtag group is over-represented in the top 25% of posts).
  - **Spearman rank correlation:** Checking monotonic relationships with hashtag count (ordinal/count vs. skewed engagement).
- **Report Effect Sizes, Not Just p-values:**  
  With large social media datasets, even tiny, practically useless differences can produce `p < 0.05`. Always pair p-values with an appropriate effect size (e.g., rank-biserial correlation / `r` for Wilcoxon, epsilon-squared `ε²` for Kruskal-Wallis, Cramér's `V` for Chi-square, Spearman's `rho`).
- **Association ≠ Causation:**  
  This is an **observational** metadata study, not a randomised A/B experiment. Finding that a certain format or hour has higher median engagement means it is *associated* with higher engagement—not that changing format or hour alone *causes* a post to go viral.
- **Popular-Posts Selection Bias (≥ 501 Likes Floor):**  
  Every post in the dataset already has **≥ 501 likes**. This means low-performing/unsuccessful posts are excluded. Findings therefore explain *what separates good/high-performing posts from even higher-performing posts*, **not** what makes a post go from 0 likes to 501 likes.
- **Missing Follower Counts → Author-Normalized Comparison:**  
  Raw engagement heavily favours larger accounts/communities with more followers. Since follower counts are not present in the dataset, Stage 2–4 should include an **author-normalized** view (e.g., post engagement relative to that author's own median or percentile) to check whether patterns hold *within* accounts rather than just reflecting big accounts posting certain formats.
- **Timezone Unverified:**  
  Timestamps in the dataset are **not verified to a specific local audience timezone** (Stage 2 should check timestamp format, e.g., Unix epoch / UTC conversion). Any "best time of day" conclusion must explicitly note this limitation—hour patterns may shift by audience timezone.
- **Reproducibility:**  
  All data processing, charts, and tests must be scripted in **R only** inside this repository so results can be rerun cleanly from scratch.

---

## 7. Dataset Context Summary

- **Source:** Kaggle — *VK Social Media Posts Metadata*  
  URL: https://www.kaggle.com/datasets/nooruzbekt/vk-social-media-posts-metadata
- **Local Files Present in `data/`:**
  - `data/vk_social_posts_dataset.csv`
  - `data/vk_filtered_posts_metadata.csv`
- **Licence / Sharing Note:** The dataset licence on Kaggle is listed as **Unknown / unspecified**. Because redistribution rights are unclear, **do NOT upload the raw or cleaned CSV files to GitHub** (add `data/*.csv` or `data/` to `.gitignore`). Share only the R code, summary notes, aggregated outputs, and Kaggle link.
- **Exact Dataset Numbers (Rows, Columns, Date Range, Unique Authors, Missing Values, Engagement Distribution):**  
  *To be verified in Stage 2 (Aniket).* No row counts, percentages, averages, or engagement metrics are assumed here to avoid unverified claims.

---

## 8. Handoff Notes for Stage 2 (Aniket)

1. Verify which of the two CSVs in `data/` is the primary raw dataset and how `vk_filtered_posts_metadata.csv` relates to it (rows, columns, differences).
2. Confirm exact row count, column names, date/timestamp range, timezone format, unique author/owner IDs, and confirm the **≥ 501 likes** minimum threshold.
3. Check for duplicates, missing values, zeros/negatives, and how **content types** and **hashtags** are encoded in the data (e.g., separate column vs. extracted from text).
4. Create clean analysis-ready features for RQ1–RQ5: `has_hashtag`, `hashtag_count`, `hour`, `time_of_day`, `weekday`, `top_25_pct` flag, and an **author-normalized** engagement metric (for authors with enough posts).
5. Double-check `.gitignore` excludes raw/cleaned CSVs before any GitHub push.
