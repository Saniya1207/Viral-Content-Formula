# Stage 2 Notes — Data Collection, Quality Checks & Cleaning (Aniket)

**Project:** *The Viral Content Formula: Analysing Engagement Drivers in High-Performing VK Social Media Posts*  
**Role:** Data Collection & Quality Specialist  
**Stage:** 2 of 5  
**Script:** `R/02_cleaning.R`  
**Language:** R (`tidyverse`)

---

## 1. Kya Kiya (What Was Done)

Maine raw Kaggle dataset ko load karke verify, clean, translate aur analysis-ready banaya. Ye exact verified numbers hain:

- **Files Verify Kiye (MD5 Check):**  
  `data/vk_social_posts_dataset.csv` aur `data/vk_filtered_posts_metadata.csv` dono files ka MD5 hash **exact same** nikla: `6ca6b43805f219b21bac3f34df4cb9dc`. Isliye primary file `data/vk_social_posts_dataset.csv` use ki gayi.
- **Dataset Size:** `23,453` rows aur `12` raw columns (cleaning ke baad `23,453` rows aur `21` clean columns).
- **Engagement Floor Check:**  
  - `Likes`: min **`501`**, max **`454,068`** (ye confirm karta hai ki dataset me sirf popular posts hain — **≥ 501 likes floor**!).
  - `Comments`: min **`0`**, max **`98,024`**.
  - `Reposts`: min **`0`**, max **`90,190`**.
- **Authors & Unique IDs:**  
  - Unique `Author ID`: **`90`**
  - Unique `Post ID`: **`23,437`** (`16` Post IDs repeat hote hain, **alag-alag authors** ke beech!)
  - Unique `Post Link`: **`23,453`** (0 duplicate links, 0 exact duplicate rows).
- **Date Range:** `2011-11-07 13:42:16` se `2024-12-06 20:20:00` tak (`tz = "UTC"` sirf parsing container ke liye use kiya — **original timezone unverified hai**!). Zyadatar posts (`22,661` / 96.6%) year `2024` ke hain.
- **Missing Values Check:**  
  - Sirf `Text` column me **`6,906` NA values** hain. Baaki saare 11 columns me `0` NA, `0` empty strings, aur `0` whitespace-only strings hain.
  - Ye `6,906` NA `Text` rows **valid media-only posts** (jaise sirf photo ya sirf video, bina caption ke) hain, isliye inhe **delete nahi kiya gaya**.
- **Russian Labels Translate Kiye (`Time of Day`):**  
  - `Утро` → `Morning` (`8,238`)
  - `День` → `Afternoon` (`8,336`)
  - `Вечер` → `Evening` (`4,241`)
  - `Ночь` → `Night` (`2,638`)
- **42 Raw Content Types ko 6 Clean Categories me Group Kiya (`findings/content_type_mapping.csv`):**  
  - `photo`: **`13,302`**
  - `video`: **`6,632`**
  - `mixed photo+video`: **`1,907`**
  - `text only`: **`1,377`**
  - `other`: **`136`** (empty, poll, doc, audio)
  - `link`: **`99`**
- **Naye Features Banaye:**  
  - `hashtag_count` aur `has_hashtag`: `"Нет"` (Russian for "No") ka matlab `0` hashtags (`23,021` posts = `98.16%`). Sirf **`432` posts (`1.84%`)** me hashtags hain (1 hashtag: `407`, 2: `20`, 3: `4`, 4: `1`).
  - `engagement` = `Likes + Comments + Reposts` (Min `514`, Q1 `1,156`, Median `2,037`, Q3 **`4,146`**, Max `496,615`).
  - `top25` = `engagement >= 4146` (Q3 threshold) → **`5,864` posts (`25.00%`)** top performers.
- **Output Files Generated:**
  - `data/vk_posts_cleaned.csv` (23,453 × 21, UTF-8)
  - `findings/cleaning_log.csv` (har step pe rows before/after/removed + reason)
  - `findings/content_type_mapping.csv` (saare 42 raw content types → 6 clean categories)

> **⚠️ Licence Warning (Important):**  
> Kaggle par is dataset ka licence **"Unknown"** hai. Redistribution rights clear nahi hain, isliye **raw ya cleaned CSV files ko GitHub par kabhi upload NA karein** (`data/*.csv` ko `.gitignore` me rakhein). Sirf R scripts, summary notes, aggregated CSV logs aur Kaggle link share karein.

---

## 2. Kyu Kiya (Why It Was Done)

1. **Duplicate Check & Reliable ID:** Dono raw CSVs ke MD5 hash check se pata chala ki woh duplicate copies hain. `Post ID` alag-alag authors ke beech repeat ho raha tha, isliye `post_link` ko unique identifier select kiya gaya taaki koi post galti se merge na ho.
2. **UTF-8 Encoding:** Dataset Russian language me hai (Text, Hashtags, Time of Day). UTF-8 explicitly pass karne se Cyrillic text corrupt nahi hota.
3. **Media Posts Bachaye:** `Text` me `6,906` NAs hone ka matlab data kharab hona nahi tha — woh photo/video posts bina caption ke the. Unhe delete karte to analysis heavily biased ho jaata.
4. **42 → 6 Grouping:** 42 chhote-chhote raw labels (e.g., `attachments:album,photo_text_with_link` with n = 1) par chart ya statistical test reliable nahi hota. 6 clear groups me map karne se RQ1 aur RQ4 clean aur interpretable ho jaate hain.
5. **Reproducible Transparency:** `cleaning_log.csv` aur `content_type_mapping.csv` save karne se teacher/examiner exact dekh sakte hain ki koi bhi row bina reason ke delete nahi ki gayi.
6. **Skewed Data ke liye `top25` & Q3:** Social media engagement heavily right-skewed hota hai (median `2,037` vs max `496,615`), isliye top 25% threshold Q3 (`4,146`) par define kiya gaya.

---

## 3. Kaunsa Code Kya Karta Hai (`R/02_cleaning.R`)

| Section | Code ka Kaam |
|---|---|
| **Section 1** | `tidyverse` load karta hai aur ensure karta hai ki `data/` aur `findings/` folders maujood hain. |
| **Section 2** | Dono raw CSVs ka `tools::md5sum()` compare karta hai, UTF-8 encoding se `vk_social_posts_dataset.csv` load karta hai, rows/cols, Likes min-max (≥501), authors, Post IDs vs Post Links print karta hai. |
| **Section 3** | Har column me `NA`, empty string `""` aur whitespace-only check karta hai. Exact duplicates, duplicate `Post Link`s, aur `Post ID` repeats across authors verify karta hai. |
| **Section 4** | `Date & Time` ko `POSIXct` me parse karta hai (`tz = "UTC"` technical container; original timezone unverified comment + console warning ke saath). `year`, `hour`, aur ordered `weekday` (`Mon`–`Sun`) banata hai. |
| **Section 5** | Russian `Time of Day` (`Утро`, `День`, `Вечер`, `Ночь`) ko English (`Morning`, `Afternoon`, `Evening`, `Night`) me convert karta hai using `case_when()` with Unicode escapes (zero deprecation warnings!). |
| **Section 6** | Saare 42 raw `Content Type` values ko exact 6 categories (`photo`, `video`, `mixed photo+video`, `link`, `text only`, `other`) me map karta hai aur table ko `findings/content_type_mapping.csv` me save karta hai. |
| **Section 7** | `hashtag_count` (`"Нет"` → 0, baaki me `#` count), `has_hashtag`, `engagement` (`Likes + Comments + Reposts`), aur `top25` (`engagement >= Q3`) calculate karta hai. |
| **Section 8** | Clean `snake_case` column names set karta hai aur `findings/cleaning_log.csv` save karta hai (row count audit trail). |
| **Section 9** | Cleaned dataset ko `data/vk_posts_cleaned.csv` me UTF-8 format me save karta hai aur final summary + licence reminder print karta hai. |

---

## 4. 5 Viva Questions & Beginner-Friendly Answers

**Q1. Dataset me 6,906 missing `Text` values thi, aapne un rows ko delete kyu nahi kiya?**  
**Ans:** Kyuki social media par bahut se posts sirf photo ya video hote hain bina kisi written caption ke (`attachments:photo_no_text`, `attachments:video_no_text`). Ye missing data error nahi hai — valid media posts hain. Inhe delete karne se photo/video categories ka analysis galat (biased) ho jaata.

**Q2. Aapne unique post identifier ke liye `Post ID` ke bajaye `Post Link` kyu choose kiya?**  
**Ans:** Cleaning check me pata chala ki `23,453` rows me unique `Post Link` `23,453` hain, lekin unique `Post ID` sirf `23,437` hain. 16 `Post ID` values alag-alag VK authors (communities) ke beech repeat ho rahi thi. `Post Link` me author ID aur post ID dono hote hain, isliye wahi truly unique key hai.

**Q3. `tz = "UTC"` use karne ke baad bhi aapne likha hai ki "timezone is unverified" — iska kya matlab hai?**  
**Ans:** R me timestamp ko parse karne ke liye ek timezone container dena zaroori hota hai, warna R laptop ke local timezone (jaise IST) ke hisaab se time shift kar sakta hai. `tz = "UTC"` sirf safe technical parsing ke liye diya gaya hai — hume dataset documentation se ye confirm nahi hai ki original VK timestamps Moscow time, UTC, ya kisi aur timezone me record hue the. Isliye RQ3 ("best time of day") me ye limitation clearly mention karni chahiye.

**Q4. Raw `Content Type` ke 42 values ko 6 categories me group kyu kiya?**  
**Ans:** Kaafi raw labels bahut rare the (jaise sirf 1 post wala label `attachments:event,photo_text_with_link`). 42 categories se charts unreadable ho jaate hain aur statistical tests ke assumptions weak pad jaate hain. Clear rules (mixed photo+video → photo → video → link → text only → other) se 6 meaningful groups bane, aur full transparency ke liye mapping `findings/content_type_mapping.csv` me save hai.

**Q5. Kya is dataset se hum ye keh sakte hain ki ek post ko 0 se viral kaise karein?**  
**Ans:** Nahi! Is dataset me har post ke **kam se kam 501 likes** already hain (popular-posts selection bias). Isliye hamare results ye batate hain ki *already successful posts* me se *even higher-performing posts* (`top25`: engagement ≥ 4,146) me kya common hai — ye nahi ki ek bilkul naye post ko 0 se 501 likes par kaise le jaayein.
