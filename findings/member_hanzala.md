# Member Notes — Hanzala (Research & Business Analyst)

**Stage:** 1 of 5  
**Role:** Research & Business Analyst  
**Project:** *The Viral Content Formula* (R only)

---

## 1. Maine Kya Kiya (What Was Done)

1. Project ka complete **research foundation** aur business framing document banaya: `R/01_research_notes.md`.
2. Ek **clearly labelled "(Assumed)"** organisation background set kiya taaki academic project ko real-world social media team ka context mil sake — bina ye claim kiye ki ye koi real client hai.
3. Clear **Problem Statement** aur **8 measurable, beginner-friendly Project Objectives** likhe (including author-normalized comparison).
4. Project scope ke **exact 5 Research Questions (RQs)** lock kiye so that poori team (Stages 2–5) same questions par kaam kare.
5. Team ke liye **Key Concepts & Methodological Rules** document kiye: median/IQR, non-parametric tests (Wilcoxon, Kruskal-Wallis, Chi-square, Spearman), effect sizes, association ≠ causation, popular-posts selection bias (≥ 501 likes), missing follower counts, aur unverified timezone.
6. Dataset source cite kiya (`vk-social-media-posts-metadata` on Kaggle) aur licence **"Unknown"** hone ki wajah se **raw/cleaned CSVs GitHub par upload na karne** ki clear warning add ki. Exact numbers invent karne ki jagah Stage 2 (Aniket) ke verification ke liye chhod diya.

---

## 2. Kyu Kiya (Why It Was Done)

- **Galat direction se bachne ke liye:** Seedha coding start karne se pehle clear problem statement aur RQs hone chahiye, warna random charts ban jaate hain jo project ke goal ko answer nahi karte.
- **Honest aur scientifically valid analysis ke liye:** Social media engagement data heavily skewed hota hai, follower counts missing hain, aur saare posts already ≥ 501 likes ke hain. Agar hum pehle se yeh rules (median/IQR, non-parametric tests, effect sizes, selection bias) set kar dein, toh baad ke stages mein galat conclusions (jaise sirf p-value dekh kar claim karna ya causation bol dena) avoid honge.
- **Data ethics / licence safety:** Kaggle dataset ka licence "Unknown" hai, isliye CSVs ko GitHub se bahar rakhna zaroori hai.
- **Zero fake numbers:** Stage 1 mein data cleaning abhi hui nahi hai, isliye maine koi row count ya stat guess nahi kiya — sab Stage 2 (Aniket) ke liye verify karne ko mark kiya hai.

---

## 3. Kaunsi File / Section Kya Karti Hai

| File / Section | Kya Karta Hai |
| :--- | :--- |
| `R/01_research_notes.md` | Poore project ka master research brief & rules document (Stage 2–5 ke liye reference). |
| — Section 1: Project Title & Overview | Project ka title, R-only scope, aur high-level goal batata hai. |
| — Section 2: Organisation Background (Assumed) | Fictional/assumed social media team context deta hai, clearly **(Assumed)** label ke saath. |
| — Section 3: Problem Statement | Main research problem clearly define karta hai (content type, hashtags, posting time). |
| — Section 4: Project Objectives | 8 clear, measurable academic objectives list karta hai (including author normalization). |
| — Section 5: Research Questions | Exact 5 RQs lock karta hai jinhe Stage 3–5 answer karenge. |
| — Section 6: Key Concepts & Methodological Notes | Team ko batata hai ki kaunse stats, tests, effect sizes, aur limitations follow karne hain. |
| — Section 7: Dataset Context Summary | Kaggle link, local CSV names, licence warning, aur "to be verified in Stage 2" note. |
| — Section 8: Handoff Notes for Stage 2 | Aniket (Data Cleaning) ke liye checklist. |
| `findings/member_hanzala.md` | Yeh file — viva prep aur mere contribution ki simple Hinglish summary. |

---

## 4. 5 Viva Questions & Easy Answers

**Q1. Aapke project ka main problem statement kya hai?**  
**Answer:** Our project studies what observable features — specifically **content type**, **hashtag usage (presence & count)**, and **posting time (time of day & weekday)** — are associated with higher engagement in high-performing VK social media posts. We are using R only for the entire analysis.

**Q2. Aapne average (mean) ke bajaye median aur IQR kyu choose kiya?**  
**Answer:** Social media engagement (likes, comments, shares, views) is heavily **right-skewed** — a few viral posts have very high numbers that pull the mean up. **Median** and **IQR (Interquartile Range)** give a much more accurate picture of a *typical* post and its spread.

**Q3. Non-parametric tests (Kruskal-Wallis, Wilcoxon, Chi-square) kyu use kar rahe ho?**  
**Answer:** Parametric tests like t-test or ANOVA assume the data is roughly normally distributed. Because social media engagement is skewed and non-normal, non-parametric tests are safer and more appropriate:
- **Wilcoxon rank-sum test** for comparing 2 groups (e.g., hashtags vs. no hashtags).
- **Kruskal-Wallis test** for comparing 3+ groups (e.g., multiple content types or weekdays).
- **Chi-square test** for categorical comparisons (e.g., top 25% posts vs. content type).

**Q4. Sirf p-value kyu kaafi nahi hai? Aur association ≠ causation ka kya matlab hai?**  
**Answer:** With a large dataset, even a tiny difference that does not matter in real life can give a small p-value (`p < 0.05`). So we also report **effect sizes** to show *how big* the difference actually is. Also, this is an **observational study**, not a controlled experiment — so if one format or time has higher engagement, it shows **association** (correlation), not **causation** (proof that it caused the engagement).

**Q5. Is dataset ki 3 major limitations kya hain?**  
**Answer:**  
1. **Popular-posts selection bias (≥ 501 likes):** Every post in the dataset already has at least 501 likes, so low-performing posts are missing. We can only study what separates good posts from even better posts.  
2. **Missing follower counts:** Big accounts naturally get more likes. Without follower counts, we need an **author-normalized comparison** to keep comparisons fair.  
3. **Unverified timezone:** The posting timestamps are not verified to the audience's local timezone, so "best time of day" findings must be interpreted carefully.  
*(Bonus point: The Kaggle dataset licence is "Unknown", so raw/cleaned CSVs should not be uploaded to GitHub.)*
