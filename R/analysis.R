# ==============================================================================
# The Viral Content Formula — Master Pipeline Script
# Runs the complete analysis in order (Stage 2 -> Stage 3 -> Stage 4).
#
# HOW TO RUN:
#   Open this project in RStudio (working directory = Viral-Content-Formula/)
#   and click "Source" (or run: source("R/analysis.R")).
#
# REQUIRED PACKAGES:
#   install.packages(c("tidyverse", "scales"))
#
# NOTE:
#   R/01_research_notes.md is the Stage 1 research framing document (Markdown).
#   Data licence on Kaggle is "Unknown" — do NOT upload data/*.csv to GitHub.
# ==============================================================================

cat("=================================================================\n")
cat("  THE VIRAL CONTENT FORMULA — RUNNING FULL R PIPELINE\n")
cat("=================================================================\n\n")

# Step 0: Check working directory and required files
required_scripts <- c(
  "R/02_cleaning.R",
  "R/03_analysis.R",
  "R/04_visualisations.R",
  "R/05_english_export.R"
)

missing_scripts <- required_scripts[!file.exists(required_scripts)]
if (length(missing_scripts) > 0) {
  stop(
    "Missing script(s): ", paste(missing_scripts, collapse = ", "),
    "\nPlease set your working directory to the project root (Viral-Content-Formula/)."
  )
}

# Step 1: Check required packages (install prompt only — does not auto-modify silently)
required_packages <- c("tidyverse", "scales")
missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)
]
if (length(missing_packages) > 0) {
  stop(
    "Missing R package(s): ", paste(missing_packages, collapse = ", "),
    "\nInstall them first with: install.packages(c('",
    paste(missing_packages, collapse = "', '"), "'))"
  )
}

# Step 2: Run Stage 2 — Data Collection, Audit & Cleaning (Aniket)
cat("\n>>> [1/4] Running R/02_cleaning.R ...\n")
source("R/02_cleaning.R", echo = FALSE, encoding = "UTF-8")

# Step 3: Export 100% English-only cleaned dataset (0 Cyrillic characters)
cat("\n>>> [2/4] Running R/05_english_export.R (English translation & export) ...\n")
source("R/05_english_export.R", echo = FALSE, encoding = "UTF-8")

# Step 4: Run Stage 3 — Features, Statistics & Hypothesis Tests on English CSV (Saniya)
cat("\n>>> [3/4] Running R/03_analysis.R (on data/vk_posts_cleaned_english.csv) ...\n")
source("R/03_analysis.R", echo = FALSE, encoding = "UTF-8")

# Step 5: Run Stage 4 — Data Visualisations on English CSV (Sainath)
cat("\n>>> [4/4] Running R/04_visualisations.R (on data/vk_posts_cleaned_english.csv) ...\n")
source("R/04_visualisations.R", echo = FALSE, encoding = "UTF-8")

cat("\n=================================================================\n")
cat("  PIPELINE COMPLETE! Check:\n")
cat("    - data/vk_posts_cleaned.csv (cleaned intermediate)\n")
cat("    - data/vk_posts_cleaned_english.csv (100% English, 0 Cyrillic — used by Stages 3 & 4)\n")
cat("    - findings/cleaning_log.csv & content_type_mapping.csv\n")
cat("    - findings/hashtag_mapping_en.csv\n")
cat("    - findings/tables/*.csv\n")
cat("    - visualisations/*.png (6 charts, 300 dpi, 16:9)\n")
cat("=================================================================\n")
