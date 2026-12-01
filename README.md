# What makes a plane crash deadly?

[![report builds](https://github.com/dho-rae/plane-crash-fatalities-ml/actions/workflows/report.yml/badge.svg)](https://github.com/dho-rae/plane-crash-fatalities-ml/actions/workflows/report.yml)

Some plane crashes leave everyone walking away; others kill everyone on board. Using a century of crash records (1918 to 2022) and fifty years of airline flight counts, this project looks at what separates the two, how the picture has changed over time, and how well a model can tell them apart.

**[Read the full report →](https://dho-rae.github.io/plane-crash-fatalities-ml/)**  (styled, with the R code behind every chart)
or the [plain version on GitHub](src/plane_crash_fatalities.md).

![Commercial crashes per million flights, by decade](figures/time_trend_rates-1.png)

## What I found

- **Airline flying has become far safer.** Commercial crashes fell from 7.4 per million flights in the 1970s to 1.3 in the 2010s, about 4.3% fewer each year, while the number of flights grew around four-fold.
- **Where in the flight a crash happens matters most.** 78% of crashes in the air were fatal, against 54% on landing. But landing crashes are so much more common that, per flight, they produce the most fatal crashes (3.47 per 10 million airline flights from 2000 to 2019, against 2.26 for crashes in the air).
- **Cause matters too.** 85% of crashes recorded as terrorism killed someone, with 5.6 times the odds of a death of a crash caused by technical failure. Terrorism has also fallen the most per flight, by 98% between the 1970s and the 2010s.
- **Region says little about whether a crash is fatal, but a lot about how often crashes happen.** Fatal shares only range from 58% to 71% by region, yet from 2000 to 2019 Africa had 3.58 fatal airline crashes per million flights, about 13 times Europe's 0.28.
- **Commercial crashes are bigger, and only slightly more likely to be fatal.** They killed 13.6 people on average against 2.1 for operational flights, and 62.7% were fatal against 60.4%. This corrects my original 2024 analysis, which found no difference.
- **A model can partly predict a fatal crash.** A random forest scored an ROC AUC of 0.76 on held-out crashes (logistic regression: 0.73), with 71.3% accuracy against 65.6% for always guessing "fatal". Much of what decides survival, such as speed, terrain and fire, isn't in the data.

## Data

| Data | Source | Licence |
|---|---|---|
| `data/plane_crashes_database.csv`: one row per crash, 1918 to June 2022 (operator, flight type and phase, country and region, people on board, deaths, cause) | [Historical Plane Crash Data](https://www.kaggle.com/datasets/abeperez/historical-plane-crash-data) on Kaggle, scraped by Abe Ceasar Perez from the [Bureau of Aircraft Accidents Archives](https://www.baaa-acro.com/) | Not stated (listed as "Unknown" on Kaggle) |
| `data/world_bank_departures.csv`, `data/world_bank_countries.csv`: airline departures by country and year | [World Bank, indicator IS.AIR.DPRT](https://data.worldbank.org/indicator/IS.AIR.DPRT), from ICAO data | CC BY 4.0 |

**Cleaning.** Of 28,508 crash records, I removed 600 with no country or region, and 3,539 listing zero people on board. Those zeros mean "not recorded": some still record deaths, and survivors (calculated as people on board minus deaths) come out negative. That leaves 24,369 crashes.

**Matching flights to crashes.** Departures are counted by country and year, so a commercial crash counts towards the per-flight rates only if its country reported flights that year. This leaves out 515 of 3,656 commercial crashes from 1970 to 2019, mostly Soviet-era crashes from before those countries appear in the World Bank series.

## Method

All analysis is in R (`src/plane_crash_fatalities.Rmd`).

- **Comparing groups:** a Welch two-sample t-test for deaths per crash (reported alongside medians, since the counts are heavily skewed), and a two-sided proportion test for the share of fatal crashes.
- **Cause and region:** logistic regression for whether a crash is fatal; one-way ANOVA with Tukey's multiple comparisons, and linear regression with residual checks, for the number of deaths.
- **Rates per flight:** crashes per million departures with exact Poisson confidence intervals, and a regression of the yearly crash rate (log scale) on year.
- **Prediction:** logistic regression and a random forest (tidymodels, ranger) predicting whether a crash is fatal from flight type, phase, region, cause, year and people on board, compared with 5-fold cross-validation and a 25% held-out test set. Deaths and survivors are excluded as predictors because they give the answer away.

## Limitations

- Flight counts cover airlines only, from 1970 to 2019, so per-flight rates are for commercial crashes. Other kinds of flying (military, business, humanitarian) show only what happens once a crash has occurred.
- Flights are counted by where an airline is registered and crashes by where they happen, so regional rates are approximate.
- The cause is "Unknown" for 26% of crashes, and record-keeping has changed a great deal over a century.
- Categories such as "Humanitarian" aren't defined in the source.
- The results describe associations in historical records, not causes.

## How to run

Requires R (4.4) and RStudio. From the project folder:

```r
renv::restore()      # install the package versions in renv.lock
source("render.R")   # builds src/plane_crash_fatalities.md and docs/index.html
```

The report downloads its fonts (Barlow, Barlow Condensed) from Google Fonts while it builds, so it needs an internet connection.

```
data/      crash records and World Bank flight counts
src/       the R Markdown report, its rendered .md and the stylesheet
figures/   charts produced by the report
docs/      the styled HTML report (published with GitHub Pages)
render.R   builds both versions of the report
```

## About

By Raeesa Dhoda. First written at Boston University in 2024 and revised in 2026, with the full dataset, corrected tests, airline flight counts and a predictive model.
