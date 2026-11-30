What makes a plane crash deadly?
================
Raeesa Dhoda
First written at Boston University, August 2024. Revised November 2026

## Why this question

Flying has never been safer, but crashes still happen, and some are far
deadlier than others. This project asks what separates a crash that
everyone walks away from and one that kills. It began in 2024 as four
questions answered with classical statistical tests. Coming back to it
in 2026, I corrected some of those answers, used the full dataset and
took it a step further, to a model that predicts whether a crash will be
fatal.

The data covers aircraft accidents worldwide from 1918 to mid-2022, one
row per crash, with the operator, type of flight, phase of flight,
region, number of people on board, deaths and the recorded cause
([Kaggle](https://www.kaggle.com/code/abeperez/exploring-trends-on-passenger-airline-crashes)).

On its own, a list of crashes can’t say how risky flying is, because it
doesn’t record how many flights went without incident. So I added the
number of commercial airline flights each year from 1970 to 2019 ([World
Bank, from ICAO
data](https://data.worldbank.org/indicator/IS.AIR.DPRT)). Throughout the
report, commercial crashes are also shown *per million flights*,
alongside the results for all crashes. For other kinds of flying there
are no flight counts, so those results describe what happens once a
crash has occurred.

## Preparing the data

The raw file has 28,508 crashes. I removed 600 with no country or
region, or with the region recorded only as “World”.

I then removed a further 3,539 crashes that list **zero people on
board**. This was the most important fix. Some of these crashes still
record deaths (an RAF crash in 1944 lists 13 crew killed and nobody on
board), and survivors are calculated as people on board minus deaths, so
they come out negative. A zero here means “not recorded”, not “empty
aircraft”. Because only 2% of those rows record any deaths, leaving them
in made crashes look far less deadly than they were, and it quietly
skewed every result in the 2024 version.

That leaves **24,369 crashes**, up to 3 June 2022. In 66% of them at
least one person died, and in 46% nobody on board survived.

For the rates per flight, I matched each commercial crash from 1970 to
2019 to its country’s flight count for that year. A crash counts only if
its country reported flights that year, which leaves out 515 of 3,656
commercial crashes. Most are in Russia, Ukraine, Taiwan, largely
Soviet-era crashes from before the World Bank series covers those
countries. I stopped at 2019 because the pandemic upended flying in 2020
and 2021.

## Has it changed over time?

![](../figures/time_trend-1.png)<!-- -->

The 1940s stand out, which fits a decade dominated by wartime military
flying. Since the 1980s the share of crashes that kill someone has
fallen steadily. The 1910s and 2020s have few crashes (64 and 252), and
the 2020s only run to mid-2022, so I wouldn’t read much into either end.

![](../figures/time_trend_rates-1.png)<!-- -->

Counting flights shows how much safer airline travel has become. The
share of crashes that kill someone has fallen, but crashes themselves
have become far rarer: from 7.4 commercial crashes per million flights
in the 1970s to 1.3 in the 2010s, and from 5.2 fatal crashes per million
flights to 0.6. A regression of the yearly crash rate (on a log scale)
on year puts the average fall at 4.3% a year (95% CI 3.9% to 4.8%, p \<
0.001). All this while the number of flights grew about 4-fold.

## Question 1: Do Commercial and Operational crashes kill different numbers of people?

![](../figures/q1_flight_type_fatalities-1.png)<!-- -->

Commercial and Operational are the two most common types of flight in
the data, so they were the natural pair to compare, and a two-sample
t-test is still the right tool. Deaths per crash are very lopsided: most
crashes kill a handful of people and a few kill hundreds. That made me
doubt the t-test at first, but with 6,427 Commercial and 7,647
Operational crashes, the central limit theorem means each group’s
average is close to normally distributed, which is what the test relies
on.

What the skew does change is how to describe the result. A few disasters
pull the averages up, so I also report medians, which describe a typical
crash.

Commercial crashes killed 13.6 people on average, against 2.1 for
Operational crashes. That’s a difference of between 10.8 and 12.2 deaths
per crash with 95% confidence (Welch t-test, p \< 0.001). The medians
point the same way: 3 people for a typical Commercial crash and 1 person
for an Operational one. The 2024 conclusion holds, now on the full data
rather than a 1,000-crash sample. When Commercial flights crash, more
people die, which makes sense given they carry more people.

## Question 2: Are Commercial crashes more likely to kill anyone at all?

| Flight type | Crashes | Crashes with a death | Share fatal |
|:------------|:--------|:---------------------|:------------|
| Commercial  | 6,427   | 4,029                | 62.7%       |
| Operational | 7,647   | 4,617                | 60.4%       |

The 2024 version concluded there was no difference here, with p = 1.
That p-value was a warning sign I missed. The test was set up to check
only whether Commercial crashes were *more* likely to be fatal, and with
the zero-on-board rows included, the data pointed the other way, so the
test could only ever say no.

Running it properly (two-sided, on the cleaned data), 62.7% of
Commercial crashes and 60.4% of Operational crashes killed at least one
person. Commercial crashes were more likely to be fatal (p = 0.005),
though the gap is modest: between 0.7 and 3.9 percentage points with 95%
confidence. Put together with Question 1, Commercial crashes are only
slightly more likely to kill someone, but they kill more people when
they do.

Flight counts only exist for airlines, so these two types can’t be
compared per flight. For commercial flights alone, there were 1.3
crashes per million flights in the 2010s, 0.6 of them fatal.

## Question 3: Does the cause of a crash affect whether anyone dies?

![](../figures/q3_crash_cause-1.png)<!-- -->

| Cause | Crashes | Share fatal | Mean deaths | Odds of a death vs Technical Failure |
|:---|:---|:---|:---|:---|
| Terrorism | 1,148 | 85% | 10.1 | 5.64 (4.75 to 6.68) |
| Weather | 1,431 | 73% | 7.3 | 2.64 (2.32 to 3.00) |
| Human Factor | 9,520 | 70% | 7.5 | 2.35 (2.20 to 2.52) |
| Unknown | 6,335 | 68% | 4.0 | 2.15 (1.99 to 2.32) |
| Other | 543 | 51% | 6.7 | 1.06 (0.89 to 1.26) |
| Technical Failure | 5,392 | 50% | 5.1 | (comparison group) |

This question asks about the *likelihood* of deaths, which is a yes/no
outcome, so this version answers it with logistic regression, which
models the chance of a yes/no event. Cause is clearly linked to whether
anyone dies (likelihood ratio test, p \< 0.001). Terrorism stands out:
85% of these crashes killed someone, and their odds of a death were 5.64
times those of a crash caused by technical failure (50% fatal).

In 2024 I used an ANOVA here, but I ran it on the yes/no fatality
indicator. ANOVA compares the averages of a measured quantity, so in
this version I use it for what it’s built for: the *number* of deaths.
Cause makes a clear difference there too (F = 49.1, p \< 0.001), with
terrorism crashes the deadliest on average (10.1 deaths). Tukey’s
multiple comparisons find that 11 of the 15 pairs of causes differ
significantly. One caution: the spread of deaths varies a lot between
causes (the largest standard deviation is 2.8 times the smallest), which
strains ANOVA’s equal-variance assumption, so the F-test is best read as
approximate.

I also changed the chart: the old one showed each cause’s share of *all*
deaths, which mostly reflected how common each cause is, so it couldn’t
back up the claim about terrorism. One caveat: the cause is “Unknown”
for 26% of crashes.

| Cause | 1970s, per 10 million flights | 2010s, per 10 million flights | Change |
|:---|:---|:---|:---|
| Human Factor | 35.64 | 7.02 | -80% |
| Technical Failure | 14.73 | 2.86 | -81% |
| Unknown | 14.63 | 1.74 | -88% |
| Weather | 4.22 | 0.56 | -87% |
| Terrorism | 2.47 | 0.06 | -98% |
| Other | 2.37 | 0.53 | -78% |

Per flight, every recorded cause of commercial crashes became rarer
between the 1970s and the 2010s. Terrorism fell the most, from 2.47 to
0.06 crashes per 10 million flights. So although terrorism crashes are
the most likely to be fatal, they’re now among the rarest.

## Question 4: Does region matter?

![](../figures/q4_region-1.png)<!-- -->

I kept the linear regression from 2024, with deaths per crash as the
outcome and region as the predictor, and ran it on the full data. Region
comes out as statistically significant (F = 80.1, p \< 0.001), but
that’s mainly because the dataset is so large. It explains just 2.2% of
the variation in deaths per crash (R²), which agrees with the 2024
finding that region tells us very little.

![](../figures/q4_residuals-1.png)<!-- -->

The residual plot shows the regression’s limits. If its assumptions
held, the points would follow the magenta line. Instead, a small number
of crashes with hundreds of deaths sit far above it. So I’d trust the
regression’s broad message (region explains little) more than its exact
coefficients. Comparing the share of fatal crashes by region, as in the
chart above, avoids the problem. Asia has the highest share (71%) and
Africa the lowest (58%). Antarctica, with 31 crashes, is left off the
chart.

![](../figures/q4_region_rates-1.png)<!-- -->

| Region | Share of crashes fatal (all flights, 1918 to 2022) | Fatal commercial crashes per million flights (2000 to 2019) |
|:---|:---|:---|
| Africa | 58% | 3.58 |
| South America | 68% | 2.46 |
| Central America | 65% | 2.02 |
| Oceania | 64% | 1.20 |
| Asia | 71% | 0.76 |
| North America | 65% | 0.53 |
| Europe | 64% | 0.28 |

Allowing for how much flying each region does changes the regional
story. By share of crashes that were fatal, the regions sit close
together. Per flight, they don’t: from 2000 to 2019, Africa had 3.58
fatal commercial crashes per million flights, about 13 times Europe’s
0.28. So region says little about whether a crash will kill anyone, but
a lot about how likely a crash is in the first place. These regional
rates are approximate: flights are counted by where an airline is
registered, crashes by where they happen.

## Phase of flight

![](../figures/flight_phase-1.png)<!-- -->

The 2024 version dropped this column. Crashes in the air, away from the
runway, were fatal 78% of the time, compared with 54% for crashes during
landing, which are more common but often survivable. Crashes on the
ground, while taxiing or parked, were fatal much less often.

| Phase | Crashes per 10 million flights | Share fatal | Fatal crashes per 10 million flights |
|:---|:---|:---|:---|
| Landing | 9.76 | 36% | 3.47 |
| In flight | 2.88 | 78% | 2.26 |
| Take-off | 3.89 | 51% | 1.98 |
| Parking | 0.14 | 25% | 0.03 |
| Taxiing | 0.31 | 11% | 0.03 |

Counting per flight adds a twist. For commercial flights from 2000 to
2019, landing crashes were by far the most common (9.76 per 10 million
flights). Only 36% of them were fatal, yet there were so many that
landing produced the most fatal crashes per flight (3.47 per 10
million), more than crashes in the air (2.26). A crash in the air is the
most likely to kill, but per flight, the riskiest moment is coming in to
land.

To compare factors on an equal footing, I fitted a logistic regression
with each factor on its own and measured how well it separates fatal
from survivable crashes using ROC AUC (0.5 is a coin toss, 1 is
perfect). Phase of flight comes out ahead of every other factor.

| Factor          | ROC AUC on its own |
|:----------------|:-------------------|
| Phase of flight | 0.63               |
| Cause           | 0.60               |
| Flight type     | 0.57               |
| Region          | 0.54               |

## Humanitarian flights

![](../figures/humanitarian-1.png)<!-- -->

Humanitarian data is the field I’m moving into, so I wanted to see how
these flights compare. The dataset doesn’t define “Humanitarian”, and
its operators suggest a broad mix of aid, rescue, medical and
firefighting work. The operators that appear most often are Private
American; Sécurité civile française; Private Mexican. Sécurité civile is
France’s civil-protection service, whose aircraft largely fight forest
fires.

There are 835 humanitarian crashes. They involve small aircraft (a
median of 3 people on board, against 5 people for other flights). 64%
were fatal, compared with 66% for everything else (p = 0.3), so when
humanitarian flights crash, they are about as likely as other flights to
end in deaths. The most common recorded cause was human factor (49%).
The rise from the 1970s probably reflects growth in this kind of flying,
but without data on how many such flights took place, that can’t be
confirmed here.

## Predicting whether a crash will be fatal

The four questions look at one factor at a time. The model asks how well
all of them *together* can tell a fatal crash from a survivable one.
This is a description of patterns in historical crashes, not a tool that
could warn of a crash in advance: the cause in particular is often only
known after an investigation.

**Set-up:**

- The outcome is whether at least one person died.
- The predictors are flight type, phase of flight, region, recorded
  cause, year, and the number of people on board (log-transformed).
- Anything that directly encodes the outcome (deaths and survivors) is
  left out.
- I held back 25% of crashes as a test set and compared two models using
  5-fold cross-validation on the rest:
  - a **logistic regression**, with flexible (spline) terms for year and
    aircraft size, which keeps the effect of each factor easy to read;
  - a **random forest**, which can pick up interactions between factors
    on its own.

| Model | ROC AUC (cross-validation) | ROC AUC (test set) | Accuracy (test set) |
|:---|---:|---:|:---|
| Logistic regression | 0.722 | 0.730 | 69.8% |
| Random forest | 0.741 | 0.758 | 71.3% |

![](../figures/model_roc-1.png)<!-- -->

On crashes the models had never seen, the random forest reached a ROC
AUC of 0.76, against 0.73 for the logistic regression. AUC is the chance
that the model rates a randomly chosen fatal crash as riskier than a
randomly chosen survivable one: 0.5 is a coin toss, 1 is perfect. Its
accuracy was 71.3%. Simply guessing “fatal” every time would score
65.6%, so the model adds real but limited information. Much of what
decides whether people survive a crash (speed, terrain, fire, rescue)
isn’t in the data.

![](../figures/model_importance-1.png)<!-- -->

Phase of flight matters most to the random forest. Permutation
importance measures how much the model gets worse when one variable is
shuffled at random, breaking its link with the outcome. The others, in
order, are people on board, cause, year, flight type, region.

| Factor                       | Level                | Odds ratio | 95% CI       |
|:-----------------------------|:---------------------|-----------:|:-------------|
| Phase (vs Landing)           | Flight               |       3.41 | 3.14 to 3.71 |
| Cause (vs Technical Failure) | Terrorism            |       3.34 | 2.69 to 4.14 |
| Cause (vs Technical Failure) | Human Factor         |       2.97 | 2.72 to 3.25 |
| Cause (vs Technical Failure) | Weather              |       2.42 | 2.07 to 2.83 |
| Cause (vs Technical Failure) | Unknown              |       2.35 | 2.13 to 2.58 |
| Flight type (vs Commercial)  | Military Government  |       1.90 | 1.70 to 2.13 |
| Flight type (vs Commercial)  | Business             |       1.83 | 1.60 to 2.08 |
| Flight type (vs Commercial)  | Specialised Services |       1.80 | 1.46 to 2.22 |

The logistic regression shows the direction of each effect while holding
the others constant. The table lists the eight strongest significant
effects. An odds ratio above 1 means higher odds of a fatal crash than
the comparison group in brackets, and below 1 means lower odds. These
are associations in historical records, not causes.

## What I’d take from this

- **Phase of flight matters most.** Crashes mid-flight were fatal 78% of
  the time, against 54% on landing. On its own it predicts a fatal crash
  better than any other factor (AUC 0.63).
- **Cause matters too.** Terrorism was the deadliest recorded cause (85%
  fatal).
- **Landing is the riskiest moment per flight.** Landing crashes are
  less often fatal, but they happen so often that they produce the most
  fatal commercial crashes per flight.
- **Region matters for how often, not how deadly.** On its own it barely
  predicts whether a crash is fatal (AUC 0.54), but per flight Africa
  had about 13 times Europe’s rate of fatal commercial crashes from 2000
  to 2019.
- **Commercial crashes are the bigger ones.** They kill more people on
  average (13.6 vs 2.1 for Operational) and are only slightly more
  likely to be fatal (63% vs 60%), which corrects my 2024 conclusion of
  “no difference”.
- **Flying is far safer than it was.** Commercial crashes fell from 7.4
  to 1.3 per million flights between the 1970s and the 2010s, about 4%
  fewer each year, and a smaller share of crashes are fatal (75% in the
  1940s, 52% in the 2010s).
- **The model helps, with limits.** Together these factors predict a
  fatal crash with an AUC of 0.76. That’s useful, but far from certain.

## Limitations

- **Flight counts cover airlines only, from 1970 to 2019.** Rates per
  flight are for commercial crashes. Flights are counted by where an
  airline is registered and crashes by where they happen, so regional
  rates are approximate. 515 commercial crashes in countries without
  flight figures for that year are left out of the rates. Other kinds of
  flying have no flight counts, so for them the report describes only
  what happens once a crash has occurred.
- **Some values are missing or uncertain.** 3,539 crashes had no record
  of how many people were on board and were excluded. The cause is
  unknown for 26% of crashes.
- **Record-keeping has changed over a century.** It’s likely that small,
  non-fatal incidents from early decades are under-recorded, which would
  push early fatal shares up.
- **Categories such as “Humanitarian” aren’t defined in the source.**

<details>

<summary>

Reproducibility
</summary>

The report reads `data/plane_crashes_database.csv` (Kaggle), plus
`data/world_bank_departures.csv` and `data/world_bank_countries.csv`
(World Bank indicator IS.AIR.DPRT, from ICAO data, licensed CC BY 4.0),
and builds from a fresh R session with `source("render.R")`, using the
package versions recorded in `renv.lock`. The R code is in
`src/plane_crash_fatalities.Rmd` in the [GitHub
repository](https://github.com/dho-rae/plane-crash-fatalities-ml).

``` r
sessionInfo()
```

    ## R version 4.4.3 (2025-02-28)
    ## Platform: aarch64-apple-darwin20
    ## Running under: macOS 26.7.3
    ## 
    ## Matrix products: default
    ## BLAS:   /System/Library/Frameworks/Accelerate.framework/Versions/A/Frameworks/vecLib.framework/Versions/A/libBLAS.dylib 
    ## LAPACK: /Library/Frameworks/R.framework/Versions/4.4-arm64/Resources/lib/libRlapack.dylib;  LAPACK version 3.12.0
    ## 
    ## locale:
    ## [1] en_US.UTF-8/en_US.UTF-8/en_US.UTF-8/C/en_US.UTF-8/en_US.UTF-8
    ## 
    ## time zone: Europe/London
    ## tzcode source: internal
    ## 
    ## attached base packages:
    ## [1] stats     graphics  grDevices datasets  utils     methods   base     
    ## 
    ## other attached packages:
    ##  [1] showtext_0.9-8     showtextdb_3.0     sysfonts_0.8.9     ranger_0.18.0     
    ##  [5] forcats_1.0.1      yardstick_1.5.0    workflowsets_1.1.1 workflows_1.3.0   
    ##  [9] tune_2.1.0         tidyr_1.3.2        tailor_0.1.0       rsample_1.3.2     
    ## [13] recipes_1.4.0      purrr_1.2.2        parsnip_1.7.0      modeldata_1.6.0   
    ## [17] infer_1.1.0        ggplot2_4.0.4      dplyr_1.2.1        dials_1.4.5       
    ## [21] scales_1.4.0       broom_1.0.13       tidymodels_1.5.0   here_1.0.2        
    ## 
    ## loaded via a namespace (and not attached):
    ##  [1] tidyselect_1.2.1    timeDate_4052.112   farver_2.1.2        S7_1.0.0           
    ##  [5] fastmap_1.2.0       digest_0.6.37       rpart_4.1.24        timechange_0.4.0   
    ##  [9] lifecycle_1.0.5     survival_3.8-3      magrittr_2.0.5      compiler_4.4.3     
    ## [13] rlang_1.3.0         tools_4.4.3         yaml_2.3.10         data.table_1.18.6.1
    ## [17] knitr_1.49          labeling_0.4.3      curl_8.2.0          DiceDesign_1.10    
    ## [21] RColorBrewer_1.1-3  withr_3.0.3         nnet_7.3-20         grid_4.4.3         
    ## [25] sparsevctrs_0.4.0   future_1.82.0       globals_0.20.0      MASS_7.3-64        
    ## [29] cli_3.6.6           rmarkdown_2.29      generics_0.1.4      rstudioapi_0.19.0  
    ## [33] future.apply_1.21.0 cachem_1.1.0        splines_4.4.3       parallel_4.4.3     
    ## [37] vctrs_0.7.3         hardhat_1.4.4       Matrix_1.7-2        jsonlite_1.9.1     
    ## [41] listenv_1.1.0       gower_1.0.2         glue_1.8.0          parallelly_1.50.0  
    ## [45] codetools_0.2-20    lubridate_1.9.5     gtable_0.3.6        tibble_3.3.1       
    ## [49] pillar_1.11.1       furrr_0.4.0         htmltools_0.5.8.1   ipred_0.9-16       
    ## [53] lava_1.11           R6_2.6.1            conflicted_1.2.0    rprojroot_2.1.1    
    ## [57] evaluate_1.0.3      lattice_0.22-6      backports_1.5.1     memoise_2.0.1      
    ## [61] renv_1.1.8          class_7.3-23        Rcpp_1.1.2          prodlim_2026.03.11 
    ## [65] xfun_0.51           pkgconfig_2.0.3

</details>
