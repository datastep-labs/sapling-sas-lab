# Play with each macro

One program per macro of the Sapling library, on the example data of the macros (`data/`). Open one, run it (**F4**),
change a parameter of the call and run it again: every parameter is listed at the end of the program, with its
default. Each program runs alone; the first one you run reads the example data (a few seconds).

## Set up a program

| Program | What the macro does |
|---|---|
| [import_xpt.sas](import_xpt.sas) | Copies SAS transport files (XPORT version 5, .xpt) into SAS data sets in a folder. |
| [study.sas](study.sas) | Starts a program: sets the study, the program and the output folder, opens the ADaM library, sets the options. |

## ADaM steps

| Program | What the macro does |
|---|---|
| [baseline.sas](baseline.sas) | Gives every record of a group the value of the group's baseline record, as a new variable such as BASE. |
| [flag_first.sas](flag_first.sas) | Flags the first or last record of each group, among the records that meet a condition, with Y. |
| [flag_if_any.sas](flag_if_any.sas) | Flags with Y every row of each subject that has a record in another data set that meets a condition. |
| [locf.sas](locf.sas) | Adds last-observation-carried-forward records (DTYPE = 'LOCF') to the analysis windows in which a group has no analysed record. |
| [merge_subject.sas](merge_subject.sas) | Copies variables from a data set with one row per subject to every row of that subject, matched by USUBJID. |
| [param_wide.sas](param_wide.sas) | Returns the values of several parameters side by side: one record per group, with the variables of each parameter. |
| [pick.sas](pick.sas) | Gives each subject the value of its first or last record in another data set, as a new variable. |
| [pool.sas](pool.sas) | Pools small groups, such as sites, into one group: a new variable that is the group, or the pooled value. |
| [relchange.sas](relchange.sas) | Returns new records with the change from the record before, relative to the normal range, flagged in ANRIND. |
| [summarize.sas](summarize.sas) | Gives each subject the sum, mean, largest or smallest value of a variable over its records in another data set. |
| [summarize_groups.sas](summarize_groups.sas) | Returns one record per group with the sum, mean, largest or smallest value of each variable over the group. |
| [tte.sas](tte.sas) | Returns one time-to-event parameter: for each subject the date of the first event, or else of the latest censoring. |
| [visits.sas](visits.sas) | Gives each record its analysis visit, AVISIT and AVISITN, from the value of its variable VISIT. |
| [windows.sas](windows.sas) | Puts each record into its analysis window by its study day, and gives it AVISIT, AVISITN and the window variables. |

## Statistics and tables

| Program | What the macro does |
|---|---|
| [adjust.sas](adjust.sas) | Adds the adjusted p-values of a family of pairs of groups to a result: one row padj per pair. |
| [ancova.sas](ancova.sas) | Returns the Type III p-value of one numeric term in a linear model, such as the test of a dose response (test = trt01pn): the test of one numeric term, not a comparison of the groups. |
| [anova.sas](anova.sas) | Returns the p-value of the F test of a one-way analysis of variance of a variable between the groups. |
| [ard.sas](ard.sas) | Writes every number of a table to a CSV file, the numbers file. |
| [chisq.sas](chisq.sas) | Returns the p-value of the Pearson chi-square test of the groups against the categories of a response. |
| [cmh.sas](cmh.sas) | Returns the p-value of the Cochran-Mantel-Haenszel test of the groups against the categories of a response, within strata. |
| [columns.sas](columns.sas) | Returns the columns of a table: one row per column, with its N and the header that shows the N. |
| [cox.sas](cox.sas) | Returns the hazard ratio of pairs of groups from a Cox proportional hazards model, with its confidence limits and p-value. |
| [csv.sas](csv.sas) | Writes the records of a listing, or the numbers of a figure, to a CSV file. |
| [describe.sas](describe.sas) | Returns the descriptive statistics of a numeric variable in each group: n, mean, SD, median, minimum and maximum. |
| [fisher.sas](fisher.sas) | Returns the p-value of Fisher's exact test of the subjects with a record against the subjects without, between groups. |
| [freq.sas](freq.sas) | Counts the subjects in each category and group, with their percent of the subjects of the group. |
| [interaction_genmod.sas](interaction_genmod.sas) | Returns the p-value of the treatment-by-subgroup interaction in a Poisson or negative binomial model of a count. |
| [interaction_glm.sas](interaction_glm.sas) | Returns the p-value of the treatment-by-subgroup interaction in a linear model of a continuous variable. |
| [interaction_logistic.sas](interaction_logistic.sas) | Returns the p-value of the treatment-by-subgroup interaction in a logistic regression of a response. |
| [interaction_phreg.sas](interaction_phreg.sas) | Returns the p-value of the treatment-by-subgroup interaction in a Cox model of a time to an event. |
| [km.sas](km.sas) | Returns the Kaplan-Meier summary of a time in each group: subjects, events, the median time and its confidence limits. |
| [layout.sas](layout.sas) | Returns the display data set of a table: one row per printed line and one column per group. |
| [logistic.sas](logistic.sas) | Returns the odds ratios of pairs of groups from a logistic regression, with their Wald confidence limits and p-values. |
| [logrank.sas](logrank.sas) | Returns the p-value of the log-rank test that compares the time to an event between the groups. |
| [lsmeans.sas](lsmeans.sas) | The ANCOVA of the groups: returns the differences of the LS means of pairs of groups in a linear model, with confidence limits and p-values. |
| [mmrm.sas](mmrm.sas) | Returns the differences of the LS means of pairs of groups at one visit from a repeated measures mixed model. |
| [proportion.sas](proportion.sas) | Returns the percent of subjects in each category and group, with its confidence interval by a method you name. |
| [rate.sas](rate.sas) | Returns the exposure-adjusted incidence rate of each group, with its exact Poisson confidence limits. |
| [rateratio.sas](rateratio.sas) | Returns the rate ratios of pairs of groups from a Poisson or negative binomial model, with confidence limits and p-values. |
| [risk.sas](risk.sas) | Returns the risk difference, relative risk or odds ratio of pairs of groups, with its confidence interval and p-value. |
| [table.sas](table.sas) | Makes a table from the stacked results in one call: %columns, %ard, %layout and %print, in that order. |
| [table_ae.sas](table_ae.sas) | Makes a table of the subjects with adverse events by system organ class and preferred term in one call. |
| [table_model.sas](table_model.sas) | Makes a table of a continuous endpoint in one call: descriptive statistics, and the LS means of a model. |
| [table_response.sas](table_response.sas) | Makes a response table in one call: the responders in each group, and the comparisons of pairs of groups. |
| [table_shift.sas](table_shift.sas) | Makes a shift table in one call: the subjects in each category at baseline against each category after baseline. |
| [table_summary.sas](table_summary.sas) | Makes a summary table of the subjects in one call, such as demographics: one block per variable. |
| [table_tte.sas](table_tte.sas) | Makes a time-to-event table in one call: the Kaplan-Meier summary, the log-rank test and the hazard ratios. |
| [table_visit.sas](table_visit.sas) | Makes a table of the descriptive statistics of each variable by group, parameter and visit in one call. |
| [termflags.sas](termflags.sas) | Returns one record per subject and term, with a flag that says whether the subject has the term. |
| [ttest.sas](ttest.sas) | Returns the difference of the means of each pair of groups, with its confidence limits and the t-test p-value. |
| [wilcoxon.sas](wilcoxon.sas) | Returns the p-value of the Wilcoxon rank-sum test of each pair of groups, with the Hodges-Lehmann shift and its limits. |
| [worst.sas](worst.sas) | Keeps the records of each subject at its worst level, such as the highest severity or toxicity grade. |

## Figures

| Program | What the macro does |
|---|---|
| [aeplot.sas](aeplot.sas) | Draws the percent and risk difference of each adverse event as PNG and RTF files and returns the numbers drawn. |
| [barplot.sas](barplot.sas) | Draws bars of the percent of each category by group as PNG and RTF files and returns the numbers drawn. |
| [boxplot.sas](boxplot.sas) | Draws box plots of a variable in each group as PNG and RTF files and returns the numbers drawn. |
| [forestplot.sas](forestplot.sas) | Draws a forest plot of estimates in subgroups as PNG and RTF files and returns the numbers drawn. |
| [kmplot.sas](kmplot.sas) | Draws the Kaplan-Meier curve of each group as PNG and RTF files and returns the numbers drawn. |
| [lineplot.sas](lineplot.sas) | Draws lines through given values, one line per group, as PNG and RTF files and returns the numbers drawn. |
| [meanplot.sas](meanplot.sas) | Draws the mean or median of each group by visit as PNG and RTF files and returns the numbers drawn. |
| [profileplot.sas](profileplot.sas) | Draws one line per subject through its values by visit as PNG and RTF files and returns the numbers drawn. |
| [scatterplot.sas](scatterplot.sas) | Draws the values of two variables against each other as PNG and RTF files and returns the numbers drawn. |

## Output

| Program | What the macro does |
|---|---|
| [print.sas](print.sas) | Prints a table or a listing with one PROC REPORT into an RTF file and a monospace listing file. |
| [stack.sas](stack.sas) | Stacks results one under another into one table, a block per result, in the order given. |
