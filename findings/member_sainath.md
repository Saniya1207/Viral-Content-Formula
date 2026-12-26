# Member Report: Sainath — Data Visualisation Specialist (Stage 4)

**Project:** The Viral Content Formula (R only)  
**Script created:** `R/04_visualisations.R`  
**Outputs created:** 6 publication-quality PNG graphs in `visualisations/`

---

## 1. Kya Kiya (What Was Done)

Maine Saniya ke verified Stage 3 analysis tables (`findings/tables/*.csv`) aur English cleaned dataset (`data/vk_posts_cleaned_english.csv`, `n = 23,453` posts, `0` Cyrillic) ko use karke **6 clean, presentation-ready PNG charts** banaye hain `visualisations/` folder mein.

- Saare numbers **dynamically R code se calculate** kiye gaye hain (koi hardcoded fake numbers nahi).
- Sirf **`tidyverse` + `scales`** packages use kiye gaye hain — koi extra package (`patchwork`, `ggrepel`) install karne ki zaroorat nahi hai, fresh RStudio mein script directly run hoti hai.
- Sirf **relative paths** use kiye hain (`data/...`, `findings/tables/...`, `visualisations/...`).
- Har graph ko generate karne ke baad **visually inspect** kiya gaya taaki koi text overlap, clipping, ya unreadable label na rahe.

**Visual inspection ke baad kiye gaye layout fixes:**
1. **Graph 1 (`01_rq1_content_type_engagement.png`):** `"Overall median: 2,037"` label `text only` boxplot ke upar overlap ho raha tha — use right margin mein alag white pill label ke saath move kiya.
2. **Graph 2 (`02_rq2_hashtags_engagement.png`):** Panel B ke bottom y-axis tick `0x` dikh raha tha — custom formatter update karke exact `0.01x` show kiya.
3. **Graph 5 (`05_rq5_top25_profile.png`):** Orange dashed `25%` baseline line `photo` aur `mixed photo+video` ke text labels ke beech se ja rahi thi — white pill backing (`geom_label`) lagaya taaki numbers 100% readable rahein.
4. **Graph 6 (`06_bonus_raw_vs_author_normalized.png`):** Facet strip titles left/right edges par cut ho rahe the — unhe 2 neat lines mein wrap kiya, aur Panel B mein 3 decimal places (`0.997x`, `0.998x`, `1.000x`, `1.019x`) show kiye taaki `< 1.0x` aur `>= 1.0x` ka difference clear dikhe.

---

## 2. Design Choices Kyun Liye? (Why Each Design Choice?)

1. **Log10 scale (`scale_y_log10()`):**
   - Engagement heavily right-skewed hai (zyadatar posts `1,000–4,000` range mein hain, lekin kuch viral posts `100,000+` tak jaate hain). Linear scale par boxes dab kar chhote ho jaate; `log10` scale par median, IQR, aur spread clearly dikhta hai. Clean comma labels (`500`, `1,000`, `2,500`, `10,000`) rakhe hain taaki audience ko log math na padhna pade.
2. **Colorblind-safe palette (Okabe-Ito inspired):**
   - Blue (`#0072B2`), Teal (`#009E73`), Amber (`#E69F00`), Orange (`#D55E00`), aur Sky Blue (`#56B4E9`) use kiye hain — colorblind viewers aur projector slides dono par easily distinguish hote hain.
3. **Small groups (`n < 100`) ko neutral grey (`#E5E7EB` / `#9CA3AF`) rakhna:**
   - Chhote groups (jaise `link`, `n = 99`, ya `other × Afternoon`, `n = 40`) chance se high median dikha sakte hain. Unhe grey karke aur `"small"` label laga kar hum viewers ko misleading conclusion se bachate hain.
4. **16:9 Widescreen @ 300 dpi (`width = 12, height = 6.75, dpi = 300`):**
   - College PPT slides (16:9) aur PDF report printing dono ke liye sharp, zero-pixelation quality deta hai, bina crop kiye.
5. **Raw + Author-Normalized comparison:**
   - Dataset mein follower counts missing hain, isliye sirf raw engagement dekhna misleading ho sakta hai. Author-normalized ratio (`engagement / author_median`) se dikhta hai ki kya difference content/hashtag ki wajah se hai ya sirf bade accounts ki wajah se.

---

## 3. Sabhi 6 Graphs Ki Short Explanation

### 1. `visualisations/01_rq1_content_type_engagement.png` — RQ1: Content Type vs Engagement
- **Chart type:** Boxplot (`log10` scale) ordered by median engagement.
- **Exact takeaway:** Reliable groups (`n >= 100`) mein `video` (median `2,217`) aur `photo` (median `2,122`) aage hain, jabki `text only` (median `1,305`) sabse peeche hai (`KW H = 607.3, p = 5.4e-129, eps² = 0.0259`, small effect). `link (n = 99, small)` ko grey kiya hai taaki use blind winner na samjha jaaye.

### 2. `visualisations/02_rq2_hashtags_engagement.png` — RQ2: Hashtags (Raw vs Author-Normalized)
- **Chart type:** 2-panel faceted boxplot (`No Hashtag, n = 23,021` vs `Has Hashtag, n = 432, 1.84%`).
- **Exact takeaway:** Raw engagement mein hashtags wale posts kaafi neeche lagte hain (`1,338` vs `2,052`, `p = 8.4e-21, r = 0.061`). Lekin author-normalized ratio mein ye gap **gayab ho jaata hai** (`0.96x` vs `1.00x`, `p = 0.242, not significant`). Matlab hashtag penalty nahi hai — author size confounder hai.

### 3. `visualisations/03_rq3_posting_time.png` — RQ3: Posting Time (Time of Day & Weekday)
- **Chart type:** 2-panel faceted bar chart with post counts (`n`) and overall median dashed line (`2,037`).
- **Exact takeaway:** Raw medians mein `Afternoon` (`2,244`) aur `Fri` (`2,156`) thode upar dikhte hain, lekin effect sizes bahut chhote hain (`time_of_day eps² = 0.0057`, `weekday eps² = 0.0009`). **Original timezone unverified hai** aur author-normalization ke baad differences gayab ho jaate hain (`p = 0.173` aur `p = 0.124`).

### 4. `visualisations/04_rq4_content_time_heatmap.png` — RQ4: Content Type × Time of Day Heatmap
- **Chart type:** Tile heatmap (`fill = median raw engagement`, grey `#E5E7EB` for `n < 100`).
- **Exact takeaway:** Reliable combinations (`n >= 100`) mein `video × Afternoon` (`2,466`), `photo × Afternoon` (`2,345`), aur `video × Morning` (`2,335`) top par hain. Small groups (`link`, `other` ke saare combos `n < 100`) grey rakhe hain taaki `other × Afternoon (n = 40)` jaisi chhoti cell winner na lage.

### 5. `visualisations/05_rq5_top25_profile.png` — RQ5: % Posts Reaching Top 25% Tier
- **Chart type:** Horizontal bar chart with `25%` overall baseline dashed line (`Top 25% cutoff >= 4,146`).
- **Exact takeaway:** Reliable groups mein `video` (`31.3%`) aur `other` (`30.1%`) baseline se upar hain, jabki `text only` sirf `8.3%` baar Top 25% mein pahunchta hai (`Chi-square Cramér's V = 0.132, small effect`). `link (n = 99, small)` ko grey kiya hai.

### 6. `visualisations/06_bonus_raw_vs_author_normalized.png` — Bonus Methodological Insight
- **Chart type:** 2-panel diverging lollipop chart centered at `1.0x` (author's own typical post).
- **Exact takeaway:** Author size control karne se effect size drastically shrink hota hai (`content_type eps²`: `0.0259 → 0.0067`; `time_of_day eps²`: `0.0057 → 0.0002, p = 0.173`) aur rankings bhi flip ho jaati hain — `text only` raw last se `1.01x` par aa jaata hai aur `other` `#2` raw se `0.78x` par gir jaata hai.

---

## 4. Code Section Map (`R/04_visualisations.R`)

| Script Section | Kya Banata Hai |
|---|---|
| Section 1 | Data load, author-normalization, summary tables load, helper functions, colorblind palette & `theme_vcf()` |
| Section 2 | `visualisations/01_rq1_content_type_engagement.png` |
| Section 3 | `visualisations/02_rq2_hashtags_engagement.png` |
| Section 4 | `visualisations/03_rq3_posting_time.png` |
| Section 5 | `visualisations/04_rq4_content_time_heatmap.png` |
| Section 6 | `visualisations/05_rq5_top25_profile.png` |
| Section 7 | `visualisations/06_bonus_raw_vs_author_normalized.png` |

---

## 5. Top 5 Viva Questions & Simple Answers

1. **Q: Engagement boxplots mein `log10` scale kyun use kiya, normal linear scale kyun nahi?**  
   **A:** Kyunki engagement data heavily right-skewed hai — zyada posts 1,000–4,000 ke beech hain aur kuch viral posts 100,000+ tak jaate hain. Linear scale par boxes neeche chipak jaate aur median/IQR dikhta nahi; `log10` scale par saare groups ka distribution clearly visible hota hai.

2. **Q: `link (n = 99)` ka median aur Top 25% rate sabse zyada hai — phir bhi use grey kyun kiya?**  
   **A:** Kyunki `n = 99` bahut chhota sample size hai (pure dataset ka sirf 0.42%). Small groups mein kuch lucky outliers median ko upar kheench sakte hain. Use grey rakh kar aur `"small"` label laga kar hum audience ko misleading conclusion se bachate hain.

3. **Q: RQ2 mein raw p-value itna chhota (`8.4e-21`) hai, phir hum hashtag penalty kyun nahi claim kar rahe?**  
   **A:** Do reasons: (1) raw effect size negligible hai (`r = 0.061`), aur (2) jab hum author-normalized ratio (`eng / author_median`) check karte hain toh difference bilkul gayab ho jaata hai (`p = 0.242`, not significant). Iska matlab hashtag nahi, balki author size ka fark tha.

4. **Q: Heatmap (Graph 4) mein small combos (`n < 100`) ko color kyun nahi diya?**  
   **A:** Agar `other × Afternoon (n = 40)` ko dark blue color dete, toh audience ko woh "best combo" lagta, jabki sirf 40 posts reliable evidence nahi hai. Neutral grey `#E5E7EB` se viewers turant reliable winners (`video × Afternoon`, `photo × Afternoon`, `video × Morning`) par focus karte hain.

5. **Q: Extra packages jaise `patchwork` ya `ggrepel` kyun use nahi kiye?**  
   **A:** Standard `ggplot2` faceting (`facet_wrap`) aur themes se same clean 2-panel layout milta hai, aur script kisi bhi fresh RStudio setup par bina extra install errors ke run ho jaati hai.
