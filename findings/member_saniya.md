# Stage 3 Notes — Exploratory & Statistical Analysis (Saniya)

**Project:** *The Viral Content Formula: Analysing Engagement Drivers in High-Performing VK Social Media Posts*  
**Role:** Data Analyst  
**Stage:** 3 of 5  
**Script:** `R/03_analysis.R`  
**Language:** R (`tidyverse` + base R `stats` — koi extra package nahi!)

---

## 1. Kya Kiya (What Was Done)

Maine `data/vk_posts_cleaned_english.csv` (`23,453` rows × `20` columns, 100% English, **`90` unique authors**) par complete descriptive aur non-parametric statistical analysis run kiya, aur saare 16 summary/test CSV tables `findings/tables/` me save kiye.

Sabse important baat: **follower count missing hai**, aur har author ke posts `2` se `500` ke beech hain (`author_median_eng` min `736`, median `1,654`, max `55,489.5`). Isliye maine har RQ ko **do tariko se** check kiya:
1. **Raw engagement** (`likes + comments + reposts`)
2. **Author-normalized ratio** (`eng_ratio_author = engagement / author_median_eng`, jahan `1.0` = us author ka apna normal median)

### Overall Dataset Distributions (Min / Q1 / Median / Q3 / Max)
- **`engagement`:** `514` / `1,156` / **`2,037`** / `4,146` / `496,615` (IQR `2,990`)
- **`likes`:** `501` / `821` / **`1,444`** / `3,050` / `454,068`
- **`comments`:** `0` / `9` / **`28`** / `86` / `98,024`
- **`reposts`:** `0` / `123` / **`335`** / `886` / `90,190`
- **`text_length`:** `0` / `0` / **`34`** / `139` / `15,746`
- **`author_n_posts` (90 authors):** `2` / `123` / `258` / `420` / `500`

### Exact Results — All 5 Research Questions (Raw vs Author-Normalized)

#### RQ1: Content Type vs Engagement
- **Raw median engagement:** `link` (`3,457`, *n=99, small group!*) > `other` (`3,214.5`, *n=136*) > `video` (`2,217`, *n=6,632*) > `photo` (`2,122`, *n=13,302*) > `mixed photo+video` (`1,813`, *n=1,907*) > `text only` (`1,305`, *n=1,377*).
- **Kruskal-Wallis (raw):** `H = 607.28`, `df = 5`, `p = 5.41e-129`, **ε² = `0.0259` (small)**, `η²(H) = 0.0257`.
- **Kruskal-Wallis (author-normalized):** `H = 156.99`, `df = 5`, `p = 4.35e-32`, **ε² = `0.0067` (negligible)**, `η²(H) = 0.0065`.
- **Author-normalization ke baad kya badla?** Raw me `other` (`3,214.5`) high dikhta tha, par apne hi author ke baseline par `other` **sabse kam** (`0.775`) nikla! Major reliable groups me **`mixed photo+video` (`1.087`)** aur **`video` (`1.059`)** ne `photo` (`0.972`) aur `text only` (`1.014`) ko beat kiya. `link` (`1.167`) small group hai (`n = 99 < 100`), isliye use final winner nahi maanna chahiye.

#### RQ2: Hashtags vs Engagement
- **Has Hashtag (`TRUE` n=432 [1.84%] vs `FALSE` n=23,021 [98.16%]):**
  - **Raw:** Bina hashtag median `2,052` vs hashtag ke saath `1,338.5` (`Z = -9.36`, `p = 8.355e-21`, **`r = 0.0611`, negligible**).
  - **Author-normalized:** `1.000` vs `0.964` (`Z = -1.17`, **`p = 0.242` — NOT significant!**, **`r = 0.0076`, negligible**).
- **Author-normalization ke baad kya badla?** **Raw difference poori tarah gayab ho gaya!** Author-level baseline control karne ke baad hashtag use karne se engagement kam ya zyada hone ka evidence nahi milta (`p = 0.242`, `r = 0.0076`).
- **Exact Count & Bucket (`0`, `1`, `2+`):**
  - `0` hashtags: `n = 23,021` (median `2,052`, author ratio `1.000`)
  - `1` hashtag: `n = 407` (median `1,366`, author ratio `0.965`)
  - `2+` hashtags: `n = 25` (*flagged `small_group_lt30 = TRUE`!* — exact: 2 → n=20, 3 → n=4, 4 → n=1)
- **Spearman Correlation:** Raw `rho = -0.0611` (`p = 7.55e-21`, negligible); Author-normalized `rho = -0.0076` (**`p = 0.2423`, NOT significant!**, negligible).

#### RQ3: Posting Time (Time of Day, Weekday, Hour) — *Timezone Unverified!*
- **Time of Day:**
  - **Raw:** `Afternoon` (`2,243.5`) > `Morning` (`2,024`) > `Night` (`1,904.5`) > `Evening` (`1,829`). KW: `H = 134.01`, `p = 7.41e-29`, **ε² = `0.0057` (negligible)**.
  - **Author-normalized:** `Night` (`1.019`) > `Morning` (`1.000`) > `Evening` (`0.998`) > `Afternoon` (`0.997`). KW: `H = 4.99`, **`p = 0.1727` — NOT significant!**, **ε² = `0.0002` (negligible)**.
- **Weekday:**
  - **Raw:** `Fri` (`2,156.5`) > `Mon` (`2,111`) > `Thu` (`2,051`) > `Sat` (`2,034`) > `Wed` (`2,016.5`) > `Tue` (`2,013`) > `Sun` (`1,903.5`). KW: `H = 20.67`, `p = 0.0021`, **ε² = `0.0009` (negligible)**.
  - **Author-normalized:** `Fri` (`1.048`) > `Thu` (`1.005`) > `Mon` (`1.000`) > `Sun` (`0.999`) > `Sat` (`0.992`) > `Wed` (`0.991`) > `Tue` (`0.985`). KW: `H = 10.02`, **`p = 0.1238` — NOT significant!**, **ε² = `0.0004` (negligible)**.
- **Author-normalization ke baad kya badla?** **Time of Day aur Weekday dono ke effects gayab ho gaye (`p > 0.05`)!** Author-level baseline control karne ke baad posting time ka meaningful difference nahi bachta. Plus, **original timezone unverified** hai (UTC sirf parsing ke liye use hua).
- **Hourly summary saved:** `findings/tables/rq3_hourly_summary.csv` (hours `0–23`).

#### RQ4: Content Type × Time of Day Combinations
- **Reliable combos rule:** Sirf **`n >= 100`** groups ko compare/highlight kiya gaya (`16` reliable combos; `8` small combos excluded from winners list).
- **Top 3 Reliable Combos (Raw):**
  1. `video × Afternoon` (`n = 2,415`, median **`2,466`**, top25 **`35.69%`**, author ratio `1.064`)
  2. `photo × Afternoon` (`n = 4,783`, median `2,345`, top25 `26.41%`, author ratio `0.960`)
  3. `video × Morning` (`n = 2,110`, median `2,335`, top25 `32.37%`, author ratio `1.098`)
- **Excluded small combos (`n < 100`, winners nahi hain!):** `other × Afternoon` (n=40), `link × Afternoon` (n=50), `other × Morning` (n=71), `link × Morning` (n=40), etc.
- **Kruskal-Wallis (16 reliable combos):**
  - **Raw:** `H = 757.98`, `df = 15`, `p = 8.01e-152`, **ε² = `0.0326` (small)**.
  - **Author-normalized:** `H = 163.14`, `df = 15`, `p = 5.80e-27`, **ε² = `0.0070` (negligible)**.

#### RQ5: Top 25% (`n = 5,864`, eng ≥ 4,146) vs Bottom 75% (`n = 17,589`)
- **Non-Circular Profile (Top 25% vs Bottom 75%):** *(Note: `likes`, `comments`, `reposts`, aur `eng_ratio_author` seedha `engagement` / `top25` define karte hain, isliye unhe circular reasoning se bachne ke liye findings mein include nahi kiya gaya.)*
  - `text_length`: `26` vs `36` chars (Wilcoxon `r = 0.085`, negligible)
  - `has_hashtag`: `0.94%` vs `2.14%`
- **Chi-square Tests (`top25` flag):**
  - vs **`content_type`**: `X² = 407.30`, `df = 5`, `p = 7.93e-86`, **Cramér's V = `0.1318` (small)** — `video` strongly over-represented (`35.42%` of top25 vs `25.90%` of bottom75; `31.32%` hit top25), `text only` strongly under-represented (`8.28%` hit top25).
  - vs `time_of_day`: `X² = 73.46`, `df = 3`, `p = 7.74e-16`, Cramér's V = `0.0560` (negligible).
  - vs `has_hashtag`: `X² = 34.68`, `df = 1`, `p = 3.88e-09`, Cramér's V = `0.0385` (negligible).
  - vs `weekday`: `X² = 12.88`, `df = 6`, `p = 0.0450`, Cramér's V = `0.0234` (negligible).

---

## 2. Kyu Kiya (Why It Was Done)

1. **Author-Normalization (Sabse bada insight!):** Follower count missing hone ki wajah se bade pages ka raw engagement naturally high hota hai. `eng_ratio_author` banane se pata chala ki **RQ2 (hashtags)** aur **RQ3 (time/weekday)** ke raw differences practically **author-size confounding** the!
2. **Non-parametric Tests + Effect Sizes:** Engagement skewed hai, isliye t-test/ANOVA ke bajaye Kruskal-Wallis, Wilcoxon, Spearman, aur Chi-square use kiye. Bade `N` (`23,453`) me tiny differences ka bhi `p < 0.05` aa jaata hai — isliye `ε²`, `r`, `rho`, aur Cramér's `V` lagana zaroori tha.
3. **Exact Tie-Corrected `Z` in `wilcox_r()`:** Jab `N = 23,453` hota hai, R ka `wilcox.test()` kabhi-kabhi `p` ko exact `0` round kar deta hai. Directly rank-based Mann-Whitney tie-corrected formula use karke maine exact `Z` aur `r` nikala (no underflow error!).
4. **Small Group Guardrails:** `link` (`n=99`), `hashtag 2+` (`n=25`), aur chhote `content_type × time_of_day` combos (`n < 100`) ko clearly flag kiya taaki chhote sample par false winners na declare hon.

---

## 3. Kaunsa Code Kya Karta Hai (`R/03_analysis.R`)

| Section | Kaam | Outputs Saved (`findings/tables/`) |
|---|---|---|
| **Section 1** | English cleaned CSV (`data/vk_posts_cleaned_english.csv`) load, explicit factor levels verify (`time_of_day`, `weekday`), per-author summary & `eng_ratio_author` compute, overall distributions print. | `author_summary.csv` |
| **Section 2** | Reusable effect-size helper functions: `kw_effect_size()`, `wilcox_r()` (exact tie-corrected Z), `cramers_v()`, `pairwise_wilcox_tidy()` (BH). | — |
| **Section 3** | RQ1: Content Type summary, KW (`raw` + `author`), BH pairwise Wilcoxon. | `rq1_content_type_summary.csv`, `rq1_pairwise_raw.csv`, `rq1_pairwise_author.csv` |
| **Section 4** | RQ2: `has_hashtag` summary & Wilcoxon (`r`), exact + bucketed (`0`, `1`, `2+`) hashtag counts, Spearman correlation. | `rq2_has_hashtag_summary.csv`, `rq2_hashtag_count_summary.csv` |
| **Section 5** | RQ3: Time of Day, Weekday, aur Hour (`0–23`) summaries, KW + BH pairwise Wilcoxon (`raw` + `author`). | `rq3_time_of_day_summary.csv`, `rq3_tod_pairwise_raw.csv`, `rq3_tod_pairwise_author.csv`, `rq3_weekday_summary.csv`, `rq3_weekday_pairwise_raw.csv`, `rq3_weekday_pairwise_author.csv`, `rq3_hourly_summary.csv` |
| **Section 6** | RQ4: Content Type × Time of Day combos, `n >= 100` reliable flag, KW across 16 reliable combos. | `rq4_combo_summary.csv` |
| **Section 7** | RQ5: Chi-square + Cramér's `V` (min expected count check), Top 25% vs Bottom 75% categorical share profile & `text_length` Wilcoxon (non-circular predictors). | `rq5_top25_comparison.csv` |
| **Section 8** | Saare 18 hypothesis tests ka consolidated table save + print. | `tests_summary.csv` |

---

## 4. 5 Viva Questions & Beginner-Friendly Answers

**Q1. Aapne mean/t-test/ANOVA ke bajaye median/Kruskal-Wallis/Wilcoxon kyu use kiya?**  
**Ans:** Social media engagement heavily right-skewed hota hai (median `2,037`, lekin max `496,615`). Kuch viral posts mean ko bahut upar kheench lete hain aur normality assumption toot jaata hai. Isliye median/IQR aur non-parametric tests (Kruskal-Wallis, Wilcoxon, Spearman) zyada accurate aur robust hain.

**Q2. Author-normalization (`eng_ratio_author`) kya hai aur isne results kaise badle?**  
**Ans:** Dataset me follower counts missing hain, isliye har post ko uske apne author ke median engagement se divide kiya (`1.0` = author ka normal post). Jab ye kiya, to **hashtags (`p = 0.242`)**, **time of day (`p = 0.173`)**, aur **weekday (`p = 0.124`)** ke differences **statistically non-significant** ho gaye! Ye prove karta hai ki raw difference zyada tar author size ki wajah se tha.

**Q3. `p-value` bahut chhota (`p < 0.001`) hone ke baad bhi effect size `negligible` kaise ho sakta hai?**  
**Ans:** Jab sample size bahut bada ho (`n = 23,453`), to bahut chhota, real-life me useless difference bhi `p < 0.001` de deta hai. `p-value` sirf batata hai ki difference chance ka hai ya nahi; **effect size** (`ε²`, `r`, Cramér's `V`) batata hai ki difference kitna **bada / practical** hai.

**Q4. RQ4 me `other × Afternoon` ka median `5,344` hai, phir aapne use winner kyu nahi bola?**  
**Ans:** Kyuki us group me sirf **`n = 40` posts** hain (`n < 100`). Chhote sample me 2–3 viral posts poore median ko misleading bana dete hain. Isliye maine `reliable_group = (n >= 100)` rule lagaya, jisme `video × Afternoon` (`n = 2,415`, median `2,466`, top25 `35.69%`) sabse reliable strong combo nikla.

**Q5. `RQ2` me `has_hashtag = TRUE` vs `FALSE` ke liye `r` calculate karte waqt aapne direct rank formula kyu use kiya?**  
**Ans:** Bade sample (`n = 23,453`) me `wilcox.test()` kabhi-kabhi floating-point precision limit ke kaaran `p-value` ko exact `0` print karta hai. Agar `qnorm(p/2)` se `Z` nikalte to `r` galat cap ho jaata (`0.2451`). Direct tie-corrected Mann-Whitney formula se exact `Z = -9.36` aur `r = 0.0611` mila (jo Spearman `rho = -0.0611` se bilkul match karta hai!).
