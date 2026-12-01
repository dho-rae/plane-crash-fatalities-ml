# Checks run on every push (see .github/workflows/report.yml), after the
# report has been rebuilt from the data with render.R:
#   1. the data files are there and complete
#   2. every figure in the README's findings and cleaning notes appears in
#      the freshly rebuilt report
# Run locally:  Rscript tests/check_report.R

failures <- character()
check <- function(ok, msg) if (!isTRUE(ok)) failures <<- c(failures, msg)

# 1. Data -----------------------------------------------------------------
crashes <- read.csv("data/plane_crashes_database.csv", fileEncoding = "UTF-8-BOM", na.strings = c("", "NA"))
check(nrow(crashes) == 28508, sprintf("expected 28,508 crash records, found %s", format(nrow(crashes), big.mark = ",")))
departures <- read.csv("data/world_bank_departures.csv", skip = 4, fileEncoding = "UTF-8-BOM", check.names = FALSE)
check(all(as.character(1970:2019) %in% names(departures)), "world_bank_departures.csv doesn't cover 1970 to 2019")
countries <- read.csv("data/world_bank_countries.csv", fileEncoding = "UTF-8-BOM", check.names = FALSE)
check(nrow(countries) > 0, "world_bank_countries.csv is empty")

# 2. README figures -------------------------------------------------------
readme <- paste(readLines("README.md", encoding = "UTF-8"), collapse = "\n")
section <- function(from, to) {
  start <- regexpr(from, readme, fixed = TRUE)
  rest <- substring(readme, start)
  substring(rest, 1, regexpr(to, rest, fixed = TRUE) - 1)
}
claims <- paste(section("## What I found", "## Data"), section("**Cleaning.**", "## Method"))
figures <- unique(regmatches(claims, gregexpr("[0-9][0-9,]*(\\.[0-9]+)?(%|×)?", claims))[[1]])

report <- paste(readLines("src/plane_crash_fatalities.md", encoding = "UTF-8", warn = FALSE), collapse = " ")
missing <- figures[!vapply(figures, function(f) grepl(f, report, fixed = TRUE), logical(1))]
check(length(missing) == 0,
      paste("README figures not found in the rebuilt report:", paste(missing, collapse = ", ")))

if (length(failures)) {
  message(paste("FAILED:", failures, collapse = "\n"))
  quit(status = 1)
}
cat(sprintf("All checks passed: data complete, and all %d README figures match the rebuilt report.\n",
            length(figures)))
