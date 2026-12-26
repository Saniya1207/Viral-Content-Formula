# Member Report: Shreya — Insights Consultant (Stage 5)

**Project:** *The Viral Content Formula: Analysing Engagement Drivers in High-Performing VK Social Media Posts*  
**Stage:** 5 of 5 (Insights, Recommendations & Limitations)  
**Outputs created:**
- `findings/recommendations.md` (Final business insights, recommendations, limitations, future scope, references)
- `findings/member_shreya.md` (Ye Hinglish member report + viva Q&A)

---

## 1. Kya Kiya (What Was Done)

Maine Stages 1–4 ke saare verified outputs (`R/01_research_notes.md`, `findings/cleaning_log.csv`, `findings/content_type_mapping.csv`, `findings/tables/*.csv`, aur `findings/member_sainath.md`) ko read aur cross-check karke final insights report **`findings/recommendations.md`** likhi.

- **Exact verified numbers:** Har number directly `findings/tables/*.csv` se liya — jaise `23,453` posts, `90` authors, `author_median_eng` range `736` to `55,489.5`, `link (n = 99)`, `other (n = 136)`, `has_hashtag = TRUE (n = 432, 1.84%)`, `2+` hashtags (`n = 25`), Top 25% cutoff `>= 4,146` (`n = 5,864`).
- **Headline finding clear rakha:** Raw engagement **author size se confounded** hai. Author-normalization (`eng_ratio_author`) ke baad hashtags (`p = 0.242`), time of day (`p = 0.1727`), aur weekday (`p = 0.1238`) ke differences **gayab ho jaate hain**, aur content type ka effect `small` (`ε² = 0.0259`) se **`negligible`** (`ε² = 0.0067`) reh jaata hai.
- **5 honest, practical recommendations** likhe — sab assumed organisation (*PulseMedia Digital* **(Assumed)**) ke context me, aur sabme clearly mention kiya ki ye **associational** hain, **causal nahi**.
- **8 thorough limitations** cover kiye (selection bias ≥ 501 likes, missing follower counts, 96.6% 2024 year skew, unverified timezone, association ≠ causation, tiny hashtag/content samples, VK platform context, aur Unknown Kaggle licence warning).
- **Future Scope + REAL verified References** add kiye (koi bhi fake URL ya DOI invent nahi kiya).

---

## 2. Kyu Kiya (Why It Was Done)

1. **Numbers ko action me badalne ke liye:** Sirf statistical tables aur charts se decision-maker ko clear answer nahi milta. `recommendations.md` batata hai ki data ka *actual practical meaning* kya hai.
2. **Overclaiming se bachne ke liye:** Bahut se student projects `p < 0.05` dekh kar bol dete hain *"Afternoon me video daalo, viral ho jaayega!"* — jo galat hai. Humne honesty se bataya ki raw differences zyada tar author size ki wajah se hain, timezone unverified hai, aur small groups (`link n=99`, `2+ hashtags n=25`) ko winner nahi maana ja sakta.
3. **Academic ethics & reproducibility:** Real references, explicit assumed organisation label, aur Kaggle licence warning (`data/*.csv` GitHub par upload na karein) project ko trustworthy aur viva-ready banate hain.

---

## 3. Kaunsi File Kya Karti Hai

| File / Section | Kaam |
|---|---|
| `findings/recommendations.md` — **Executive Summary** | 1-paragraph headline finding: author size confounding + practical takeaway. |
| `findings/recommendations.md` — **Key Findings (RQ1–RQ5)** | Har RQ ke exact raw aur author-normalized numbers, tables/charts links, aur small-group guardrails. |
| `findings/recommendations.md` — **Recommendations (5 points)** | Evidence-backed, honest actions (*PulseMedia Digital* — Assumed); har point me "associational, not causal" note. |
| `findings/recommendations.md` — **Limitations (8 points)** | Saare dataset aur method limitations honestly documented. |
| `findings/recommendations.md` — **Future Scope & References** | Follow-up study ideas + sirf real working references. |
| `findings/member_shreya.md` | Simple Hinglish summary + viva preparation Q&A. |

---

## 4. 5 Viva Questions & Beginner-Friendly Answers

**Q1. Is poore project ka sabse bada finding ek sentence me kya hai?**  
**Ans:** Raw social media engagement zyada tar **author size** (bade vs chhote accounts) ki wajah se alag dikhta hai; jab har post ko uske apne author ke baseline (`eng_ratio_author`) se compare karte hain, to hashtag aur posting time ke differences bilkul gayab ho jaate hain aur content type ka effect bahut chhota (`negligible`, `ε² = 0.0067`) reh jaata hai.

**Q2. Aapne "association ≠ causation" baar-baar kyu likha hai?**  
**Ans:** Kyunki ye ek observational metadata study hai, koi randomized A/B experiment nahi. Agar `video` posts ke likes zyada hain, to iska matlab ye nahi ki sirf format badalne se likes badhenge — ho sakta hai bade accounts ya better topics wale posts zyada video use karte hon.

**Q3. Agar `video × Afternoon` ka raw median sabse high reliable combo hai (`2,466`), to aapne "Afternoon me post karo" recommendation kyu nahi di?**  
**Ans:** Do reasons: (1) Author-normalization ke baad `time_of_day` statistically **non-significant** ho jaata hai (`p = 0.1727`, `ε² = 0.0002`), aur (2) dataset ka **original timezone unverified** hai. Isliye exact clock hour prescribe karna scientifically galat hota.

**Q4. Raw me `other` content type #2 par tha (`3,214.5`) — phir report me use winner kyu nahi bola?**  
**Ans:** Author-normalization ke baad `other` (`n = 136`) #2 raw se **sabse neeche (`0.775x`)** gir gaya! Iska matlab `other` posts un authors ne daale the jinki normal reach pehle se high thi — format khud strong nahi tha.

**Q5. Dataset ke 3 sabse important limitations kaunse hain?**  
**Ans:** (1) **Popular-posts selection bias** (saare posts me ≥ 501 likes already hain, low posts missing hain); (2) **Follower counts missing** (authors ke median engagement me `736` se `55,489.5` tak ka gap hai); aur (3) **Year skew & timezone** (`96.6%` posts 2024 ke hain aur original timezone unverified hai).
