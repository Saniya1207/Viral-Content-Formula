# ==============================================================================
# The Viral Content Formula — Simple Master Script
# Runs all R scripts in order:
#   1. R/02_cleaning.R        -> cleans raw CSV
#   2. R/05_english_export.R  -> creates 100% English CSV (0 Cyrillic)
#   3. R/03_analysis.R        -> runs simple stats & tests on English CSV
#   4. R/04_visualisations.R  -> creates 6 PNG graphs from English CSV
#
# HOW TO RUN IN RSTUDIO:
#   1. Set working directory to Viral-Content-Formula/
#   2. install.packages(c("tidyverse", "scales"))   # first time only
#   3. source("R/analysis.R")
# ==============================================================================

source("R/02_cleaning.R",       encoding = "UTF-8")
source("R/05_english_export.R", encoding = "UTF-8")
source("R/03_analysis.R",       encoding = "UTF-8")
source("R/04_visualisations.R", encoding = "UTF-8")

cat("\nALL DONE! Outputs saved to data/, findings/tables/, and visualisations/.\n")
