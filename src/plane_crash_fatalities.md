Plane Crash Fatalities
================
2024-08-14

# Plane Crash Fatalities

**Author:** Raeesa Dhoda

### Introduction

Despite significant advancements in both technology and safety
protocols, plane crashes still pose a grave threat. Understanding the
factors that contribute to plane crash fatalities could inform
preventive measures in the aviation industry.

This project explores a dataset
(<https://www.kaggle.com/code/abeperez/exploring-trends-on-passenger-airline-crashes>)
containing a record of every aircraft mishap between the years of 1918
and 2022, some of which culminated in fatalities and others of which did
not.

It delineates every flight record that suffered a crash in that
interval, and the following information pertinent to each record:

- Airline operator
- Region in which the accident took place
- Number of passengers aboard
- Consequential fatalities
- Reason for the calamity

The objective of this research is to assess the relationship between
various factors, such as *region*, *flight_type* or *crash_cause*, and
the number of fatalities in plane crashes. By answering the following
research questions, we aim to uncover patterns or associations that
could potentially guide improvements in aviation safety standards:

1.  Is there a significant difference in the number of fatalities
    between any two flight types (let us examine the most frequent two)?

2.  Is there a significant difference in the proportion of flights that
    result in fatalities between the aforementioned flight types?

3.  Does the cause of the crash significantly affect the likelihood of
    fatalities?

4.  How does the region affect the number of fatalities in plane
    crashes?

------------------------------------------------------------------------

``` r
plane_crashes <- read.csv(here("data", "plane_crashes_database.csv"), fileEncoding = "UTF-8-BOM")
plane_crashes <- data.frame(plane_crashes)
plane_crashes$year <- substr(plane_crashes$date, 1, 4)
plane_crashes$date <- NULL
plane_crashes$flight_phase <- NULL
columns <- c("operator", "flight_type", "country", "region", "total_on_board",
             "crew_on_board", "crew_fatalities", "passengers_on_board",
             "passenger_fatalities", "total_fatalities", "total_survivors", 
             "crash_cause", "year")
plane_crashes <- na.omit(plane_crashes[columns])
plane_crashes$has_fatalities <- ifelse(plane_crashes$total_fatalities > 0, 1, 0)
plane_crashes <- plane_crashes[plane_crashes$region != "World", ]

head(plane_crashes)
```

    ##                                   operator flight_type      country region
    ## 1                           Japan Airlines  Commercial        Japan   Asia
    ## 2 Turkish Airlines - THY Türk Hava Yollari  Commercial       France Europe
    ## 3         Pan American World Airways - PAA  Commercial        Spain Europe
    ## 5          Saudi Arabian Airlines - SAUDIA  Commercial        India   Asia
    ## 6          Saudi Arabian Airlines - SAUDIA  Commercial Saudi Arabia   Asia
    ## 7          Malaysian Airlines System - MAS  Commercial      Ukraine Europe
    ##   total_on_board crew_on_board crew_fatalities passengers_on_board passenger_fatalities
    ## 1            524            15              14                 509                  506
    ## 2            346            12              12                 334                  334
    ## 3            396            16               9                 380                  326
    ## 5            312            23              23                 289                  289
    ## 6            301            14              14                 287                  287
    ## 7            298            15              15                 283                  283
    ##   total_fatalities total_survivors       crash_cause year has_fatalities
    ## 1              520               4      Human Factor 1985              1
    ## 2              346               0 Technical Failure 1974              1
    ## 3              335              61      Human Factor 1977              1
    ## 5              312               0      Human Factor 1996              1
    ## 6              301               0             Other 1980              1
    ## 7              298               0         Terrorism 2014              1

``` r
set.seed(3286)

sampled_plane_crashes <- plane_crashes[sample(nrow(plane_crashes), 1000), ]
```

I have created an additional binary parameter, *has_fatalities*, to
indicate whether a flight was casualty-free in spite of its crash or
whether at least one fatality occurred as a consequence. 0 indicates no
fatalities, and 1 is indicative of at least one.

To preprocess the data for analysis as it were, I have removed null
values and thereby avoided potential biases or inaccuracies.

We also take a random sample of 1000 records to lessen the computational
load and make our large data set more manageable for the following
analyses, all whilst maintaining robustness.

------------------------------------------------------------------------

#### Question 1: Is there a significant difference in the number of fatalities between the two most frequent flight types?

    ## 
    ## Operational  Commercial 
    ##        7985        7785

    ## 
    ##  Welch Two Sample t-test
    ## 
    ## data:  flight_type1 and flight_type2
    ## t = 5.4832, df = 277.36, p-value = 9.4e-08
    ## alternative hypothesis: true difference in means is not equal to 0
    ## 95 percent confidence interval:
    ##   6.251067 13.253552
    ## sample estimates:
    ## mean of x mean of y 
    ## 11.556364  1.804054

![](../figures/q1_flight_type_fatalities-1.png)<!-- -->

I want to evaluate the difference in the number of fatalities between
the two most frequent flight types, namely Commercial and Operational
flights.

We use the t-test generally to determine whether there are significant
differences between the means of two independent groups. In this case,
it allows us to compare the average number of fatalities in both types
of flights.

With both a t-statistic of the above magnitude as well as the associated
p-value of 9.4e-08, we can infer that there is indeed a highly
statistically significant difference between the two, with Commercial
flights having a greatly higher average number of fatalities.

The low p-value also suggests that the observed difference is not due to
random chance.

The confidence interval, 6.25 to 13.25, for the true difference in means
does not include zero, reinforcing our conclusion that there is a higher
risk or severity associated with Commercial flight crashes.

The boxplot corroborates the t-test even by exhibiting a greater
variability in the count of fatalities for Commercial flights
comparatively. However, the presence of outliers does serve to highlight
extreme cases that might influence the overall mean.

------------------------------------------------------------------------

#### Question 2: Is there a significant difference in the proportion of flights that result in fatalities between Commercial and Operational flights?

    ## 
    ##  2-sample test for equality of proportions without continuity correction
    ## 
    ## data:  c(count_fatalities_ft1, count_fatalities_ft2) out of c(total_flights_ft1, total_flights_ft2)
    ## X-squared = 57.588, df = 1, p-value = 1
    ## alternative hypothesis: greater
    ## 95 percent confidence interval:
    ##  -0.07315241  1.00000000
    ## sample estimates:
    ##    prop 1    prop 2 
    ## 0.5189467 0.5790858

Above, we understood the difference in fatality count between Commercial
and Operational flights. However, in order to make a well-rounded
conclusion we should compare the relative proportions of either flight
types with fatalities.

Let our null hypothesis be that there is no difference in proportions
between Commercial and Operational flights and our alternative
hypothesis be that the proportion of fatal flights does differ between
either flight type.

Generally, a proportion test would be used to compare two proportions.
Here it serves to assess the relative risk of fatalities in the two
flight types.

From the proportion test conducted above, the p-value of 1 indicates
that there is no statistically significant difference between the
proportions of fatalities in either flight type, even in spite of
observed proportions. We therefore cannot reject the null hypothesis.

The confidence interval is consistent with this, in that it includes 0
and also ranges from negative to positive values.

Ultimately, there is no significant evidence to support the claim that
the proportion of fatalities is greater in one flight type compared to
the other. So whilst the severity of fatalities might differ as we
discovered previously, the likelihood of a crash resulting in fatalities
is similar across both flight types.

------------------------------------------------------------------------

#### Question 3: Does the cause of the crash significantly affect the likelihood of fatalities?

![](../figures/q3_crash_cause-1.png)<!-- -->![](../figures/q3_crash_cause-2.png)<!-- -->

    ##              Df Sum Sq Mean Sq F value   Pr(>F)    
    ## crash_cause   5   11.3  2.2599   9.712 4.53e-09 ***
    ## Residuals   994  231.3  0.2327                     
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

The bar plot provides a clear visualisation of which crash causes are
most deadly.

The mosaic plot similarly reveals to us how certain crash causes are
more likely associated with fatalities.

Notice that although almost half of all occurrences can be attributed to
human error, the cause with the highest fatality rate is not that but
rather terrorism.

To determine whether the cause of the crash significantly affects the
occurrence of fatalities we perform the ANOVA test which typically
compares the means of three or more groups to determine whether at least
one differs significantly.

The very small p-value indicates that the effect that the crash cause
has on the likelihood of fatalities is decidedly statistically
significant.

The F-value, 9.712, is by contrast relatively large which reinforces
this same idea.

Given these, we can conclude that the causes of crashes do play a
significant role in determining whether fatalities occur because the
differences in proportions of fatalities among different crash causes
are, again, statistically significant.

------------------------------------------------------------------------

#### Question 4: How does the region affect the number of fatalities in plane crashes?

![](../figures/q4_region-1.png)<!-- -->

    ## 
    ## Call:
    ## lm(formula = total_fatalities ~ region, data = sampled_plane_crashes)
    ## 
    ## Residuals:
    ##    Min     1Q Median     3Q    Max 
    ##  -7.00  -5.81  -2.92  -0.42 328.58 
    ## 
    ## Coefficients:
    ##                       Estimate Std. Error t value Pr(>|t|)   
    ## (Intercept)             6.0926     2.2266   2.736  0.00633 **
    ## regionAntarctica       -2.0926    16.5130  -0.127  0.89918   
    ## regionAsia              0.9074     2.4977   0.363  0.71647   
    ## regionCentral America  -0.2801     3.0234  -0.093  0.92621   
    ## regionEurope            0.3295     2.4607   0.134  0.89349   
    ## regionNorth America    -3.1708     2.4225  -1.309  0.19086   
    ## regionOceania          -1.7267     3.3893  -0.509  0.61054   
    ## regionSouth America    -1.7270     2.7994  -0.617  0.53743   
    ## ---
    ## Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
    ## 
    ## Residual standard error: 16.36 on 992 degrees of freedom
    ## Multiple R-squared:  0.01017,    Adjusted R-squared:  0.003186 
    ## F-statistic: 1.456 on 7 and 992 DF,  p-value: 0.1793

The barplot above illustrates which regions in fact have the highest
fatalities.

Moreover, to examine the relationship between region and fatality count
we shall construct a linear regression model. Linear regression is used
to model the relationship between a dependent variable, in this instance
*total_fatalities*, and one or more independent variables, *region*.

The low F-statistic value, 1.456, indicates that *region* does not
significantly explain a significant proportion of the variance in
*total_fatalities*.

The model has a very low R-squared value, suggesting that other factors
are likely more influential in determining the number of fatalities in
plane crashes.

------------------------------------------------------------------------

### Conclusion

All in all, this analysis sheds insight into the factors influencing
plane crash fatalities. Our findings indicate that certain flight types
and crash causes significantly impact the severity and likelihood of
fatalities, whereas regional differences appear to have a less
pronounced effect.

To further enhance the robustness of our conclusions, I would advise
increasing the sample size to capture a broader range of incidents and
reduce the impact of random variations.

Additionally, sifting for outliers might highlight unique circumstances
that warrant separate investigation and may even currently be skewing
the overall results.

Future studies could always consider incorporating a wider array of
variables to develop a more comprehensive understanding of the factors
that contribute to plane crash outcomes and ultimately better predict
and mitigate the risks associated with aviation incidents.
