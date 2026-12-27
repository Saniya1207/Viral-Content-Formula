# Member Report — Shreya Gade (725)

**Role:** Insights Consultant  
**Stage:** 5 of 5  
**Project:** *The Viral Content Formula: Analysing Engagement Drivers in High-Performing VK Social Media Posts* (R only)  
**Outputs:** [`findings/recommendations.md`](recommendations.md), [`findings/725_shreya_gade.md`](725_shreya_gade.md)

---

## 1. What Was Done

Reviewed and cross-checked all verified outputs from Stages 1–4 (`R/01_research_notes.md`, `findings/cleaning_log.csv`, `findings/content_type_mapping.csv`, `findings/tables/*.csv`, and `findings/724_sainath_gadakh.md`) and authored the final consulting report **`findings/recommendations.md`**.

- **Cross-checked exact figures directly from CSVs:** Verified `23,453` posts, `90` authors, `author_median_eng` range **`736` to `55,489.5`** (catching and fixing a 1-digit typo in earlier notes), `link (n = 99)`, `other (n = 136)`, `has_hashtag = TRUE (n = 432, 1.84%)`, `2+` hashtags (`n = 25`), and Top 25% cutoff `≥ 4,146` (`n = 5,864`).
- **Highlighted the headline finding clearly:** Raw engagement differences shrink drastically once normalized per author (`eng_ratio_author`). Hashtags (`p = 0.242`), time of day (`p = 0.1727`), and weekday (`p = 0.1238`) become non-significant, and content type drops from small (`ε² = 0.0259`) to negligible (`ε² = 0.0067`).
- **Avoided circular reasoning & unsupported claims:** Excluded `likes`, `comments`, `reposts`, and `eng_ratio_author` as RQ5 findings about `top25` (since they define `engagement`/`top25`), and avoided claiming which account sizes used hashtags more without an account-level test.
- **Delivered 5 practical, honest recommendations** framed for *PulseMedia Digital* **(Assumed)** — every point explicitly marked **associational, not causal**.
- **Documented 8 honest limitations**, concrete **future scope**, and **6 verified real references** (no invented URLs or DOIs).

---

## 2. Why It Was Done

1. **Turning statistics into decisions:** Tables and charts alone do not tell a reader what to *do*. `recommendations.md` translates numbers into clear, cautious, practical guidance.
2. **Preventing overclaiming:** Student projects often read `p < 0.05` and conclude *"post video in the afternoon to go viral."* Our report honestly explains author-level confounding, unverified timezone, small-group uncertainty, and non-causal scope.
3. **Academic integrity & ethics:** Verified references, clearly labelled `(Assumed)` business context, and the Kaggle licence warning (`data/*.csv` excluded from GitHub) keep the work trustworthy and viva-ready.

---

## 3. File & Section Guide

| File / Section | Purpose |
| :--- | :--- |
| `findings/recommendations.md` — **Executive Summary** | Concise headline takeaway comparing raw vs. author-normalized results. |
| **Key Findings (RQ1–RQ5)** | Exact raw and author-normalized numbers from CSV tables with small-group guardrails. |
| **Recommendations (5 points)** | Practical, non-circular, associational actions for *PulseMedia Digital* **(Assumed)**. |
| **Limitations (8 points)** | Honest assessment of selection bias, missing followers, year skew, timezone, and licence. |
| **Future Scope & References** | Follow-up research ideas and 6 verified real references. |
| `findings/725_shreya_gade.md` | This file — English summary and viva preparation guide. |

---

## 4. Five Viva Questions & Answers

**Q1. What is the single most important takeaway of the entire project?**  
**Answer:** Raw engagement differences largely disappear once each post is normalized against its own author's median (`eng_ratio_author`). Hashtags (`p = 0.242`), time of day (`p = 0.1727`), and weekday (`p = 0.1238`) become non-significant, and content type shrinks from small (`ε² = 0.0259`) to negligible (`ε² = 0.0067`).

**Q2. Why do we repeat "association ≠ causation" throughout the report?**  
**Answer:** Because this is an observational dataset, not a randomized A/B experiment. Even if `video` posts show higher engagement, we cannot prove format *causes* higher engagement — unobserved factors like topic, budget, or creator fame may explain it.

**Q3. Why didn't we recommend "always post in the afternoon" when `video × Afternoon` has the highest reliable raw median (`2,466`)?**  
**Answer:** Two reasons: (1) after author-normalization, `time_of_day` is statistically non-significant (`p = 0.1727`, `ε² = 0.0002`); and (2) the dataset's **original timezone is unverified**, so prescribing exact clock hours would be misleading.

**Q4. Why did we exclude `likes`, `comments`, `reposts`, and `eng_ratio_author` as RQ5 findings about `top25` posts?**  
**Answer:** Because `engagement` is literally `likes + comments + reposts`, and `top25` is defined as the top 25% of `engagement`. Calling them "findings" about `top25` posts would be circular reasoning.

**Q5. What are the three biggest limitations of this dataset?**  
**Answer:** (1) **Popular-posts selection bias** (all posts have `≥ 501` likes; low-performing posts are missing); (2) **Missing follower counts** (author medians span `736` to `55,489.5`); and (3) **Year skew & unverified timezone** (`96.6%` of posts are from `2024`, and the timestamp timezone is undocumented).
