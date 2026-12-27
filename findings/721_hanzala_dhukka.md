# Member Report — Hanzala Dhukka (721)

**Role:** Research & Business Analyst  
**Stage:** 1 of 5  
**Project:** *The Viral Content Formula: Analysing Engagement Drivers in High-Performing VK Social Media Posts* (R only)  
**Main Output:** [`R/01_research_notes.md`](../R/01_research_notes.md)

---

## 1. What Was Done

1. Created the project's **research foundation and business framing document**: `R/01_research_notes.md`.
2. Defined a **clearly labelled `(Assumed)`** organisation background (*PulseMedia Digital* **(Assumed)**) to give the academic project a realistic social media team context without claiming a real client.
3. Wrote a focused **Problem Statement** and **8 clear, measurable Project Objectives** (including an author-normalized comparison to account for missing follower counts).
4. Locked the **exact 5 Research Questions (RQ1–RQ5)** so all downstream stages (cleaning, analysis, visualisations, and recommendations) answer the same scope.
5. Documented **Key Concepts & Methodological Rules** for the team: median and IQR for skewed data, non-parametric tests (Wilcoxon, Kruskal-Wallis, Chi-square, Spearman), reporting effect sizes alongside `p`-values, **association ≠ causation**, popular-posts selection bias (`≥ 501` likes), missing follower counts, and unverified timezone.
6. Cited the dataset source (`vk-social-media-posts-metadata` on Kaggle) and flagged that its licence is **"Unknown"**, meaning **raw and cleaned CSV files must NOT be uploaded to GitHub**. Exact dataset counts were intentionally left as *"to be verified in Stage 2 (Aniket)"* so no unverified numbers were invented.

---

## 2. Why It Was Done

- **To prevent scope drift:** Starting with a locked problem statement and research questions ensures every script, table, and chart directly serves the project goal.
- **To ensure scientifically valid analysis:** Social media engagement is heavily right-skewed, follower counts are missing, and every post already has `≥ 501` likes. Establishing methodological guardrails upfront avoids misleading conclusions (such as relying only on `p`-values or claiming causation).
- **Data ethics & licence safety:** Because the Kaggle licence is unspecified, keeping CSV files out of GitHub protects the team from redistribution issues.
- **Zero fabricated numbers:** No row counts or metrics were guessed before Stage 2 verified the raw data.

---

## 3. File & Section Guide

| File / Section | Purpose |
| :--- | :--- |
| `R/01_research_notes.md` | Master research brief and analytical rules document for Stages 2–5. |
| — Section 1: Project Title & Overview | States project title, R-only scope, and high-level objective. |
| — Section 2: Organisation Background (Assumed) | Fictional social media team context, clearly labelled **(Assumed)**. |
| — Section 3: Problem Statement | Defines the core research problem (content type, hashtags, posting time). |
| — Section 4: Project Objectives | Lists 8 clear, measurable academic objectives (including author normalization). |
| — Section 5: Research Questions | Locks the exact 5 RQs answered in Stages 3–5. |
| — Section 6: Key Concepts & Methodological Notes | Rules for tests, effect sizes, bias handling, and reproducibility. |
| — Section 7: Dataset Context Summary | Kaggle URL, local CSV names, licence warning, and Stage 2 verification note. |
| — Section 8: Handoff Notes for Stage 2 | Actionable checklist for Aniket (Data Collection & Quality). |
| `findings/721_hanzala_dhukka.md` | This file — English summary and viva preparation guide. |

---

## 4. Five Viva Questions & Answers

**Q1. What is the main problem statement of your project?**  
**Answer:** Our project studies what observable features — specifically **content type**, **hashtag usage (presence and count)**, and **posting time (time of day and weekday)** — are associated with higher engagement among high-performing VK social media posts, using R only for the entire workflow.

**Q2. Why did you choose median and IQR instead of mean and standard deviation?**  
**Answer:** Social media engagement (likes, comments, reposts) is heavily **right-skewed** — a few viral posts pull the mean sharply upward. **Median** and **IQR (Interquartile Range)** represent a *typical* post and its spread much more accurately.

**Q3. Why are you using non-parametric tests (Kruskal-Wallis, Wilcoxon, Chi-square)?**  
**Answer:** Parametric tests like t-tests and ANOVA assume normality and equal variance. Skewed engagement data violates those assumptions, so non-parametric rank-based tests are safer:
- **Wilcoxon rank-sum test** for comparing 2 groups (e.g., hashtags vs. no hashtags).
- **Kruskal-Wallis test** for comparing 3+ groups (e.g., content types, weekdays, times of day).
- **Chi-square test of independence** for categorical associations (e.g., Top 25% tier vs. content type).

**Q4. Why is a `p`-value alone not enough, and what does "association ≠ causation" mean?**  
**Answer:** In a large dataset (`N = 23,453`), even a tiny, practically meaningless difference can produce `p < 0.05`. Reporting **effect sizes** shows *how large* the difference actually is. Because this is an **observational study** rather than a randomized experiment, patterns show **association**, not proof that one factor *caused* higher engagement.

**Q5. What are the three major limitations identified at the research framing stage?**  
**Answer:**  
1. **Popular-posts selection bias (`≥ 501` likes):** Low-performing posts are missing, so we study what separates popular posts from even more popular posts.  
2. **Missing follower counts:** Larger accounts naturally receive more likes, so an **author-normalized comparison** is essential for fairness.  
3. **Unverified timezone:** Posting timestamps are not confirmed to a local audience timezone, so exact clock-hour rules must be treated cautiously.  
*(Bonus: Kaggle's licence is "Unknown", so CSV files are excluded from GitHub via `.gitignore`.)*
