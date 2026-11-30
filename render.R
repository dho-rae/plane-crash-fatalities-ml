# Build the report in both formats:
#   src/plane_crash_fatalities.md  - plain version that GitHub shows in the repo
#   docs/index.html                - styled version for GitHub Pages
rmarkdown::render("src/plane_crash_fatalities.Rmd", output_format = "all")
dir.create("docs", showWarnings = FALSE)
file.copy("src/plane_crash_fatalities.html", "docs/index.html", overwrite = TRUE)
message("Done: src/plane_crash_fatalities.md and docs/index.html")
