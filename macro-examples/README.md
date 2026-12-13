# Macro examples and definitions

Choose **Example** to run a call in the lab or **Definition** to read the macro in [sapling-sas](https://github.com/datastep-labs/sapling-sas/tree/main/macros).

**Production use requires a paid Sapling license.** For pricing, contact DataStep Labs at [datastep.studio@gmail.com](mailto:datastep.studio@gmail.com).
If your version grants free use during [Early Access](https://github.com/datastep-labs/sapling-sas/blob/main/LICENSE), that exception lasts until your entitlement ends.

One program per macro of the Sapling library, on the example data of the macros (`data/`). Open one, run it (**F4**),
change a parameter of the call and run it again: every parameter is listed at the end of the program, with its
default. Each program runs alone; the first one you run reads the example data (a few seconds).

## Set up a program

| Example | Definition | What the macro does |
|---|---|---|
| [import_xpt.sas](import_xpt.sas) | [Read %import_xpt](https://github.com/datastep-labs/sapling-sas/blob/main/macros/import_xpt.sas#L72) | Copies SAS transport files (XPORT version 5, .xpt) into SAS data sets in a folder. |
| [study.sas](study.sas) | [Read %study](https://github.com/datastep-labs/sapling-sas/blob/main/macros/study.sas#L106) | Starts a program: sets the study, the program and the output folder, opens the ADaM library, sets the options. |

## ADaM steps

| Example | Definition | What the macro does |
|---|---|---|
| [baseline.sas](baseline.sas) | [Read %baseline](https://github.com/datastep-labs/sapling-sas/blob/main/macros/baseline.sas#L92) | Gives every record of a group the value of the group's baseline record, as a new variable such as BASE. |
| [flag_first.sas](flag_first.sas) | [Read %flag_first](https://github.com/datastep-labs/sapling-sas/blob/main/macros/flag_first.sas#L85) | Flags the first or last record of each group, among the records that meet a condition, with Y. |
| [flag_if_any.sas](flag_if_any.sas) | [Read %flag_if_any](https://github.com/datastep-labs/sapling-sas/blob/main/macros/flag_if_any.sas#L76) | Flags with Y every row of each subject that has a record in another data set that meets a condition. |
| [locf.sas](locf.sas) | [Read %locf](https://github.com/datastep-labs/sapling-sas/blob/main/macros/locf.sas#L102) | Adds last-observation-carried-forward records (DTYPE = 'LOCF') to the analysis windows in which a group has no analysed record. |
| [merge_subject.sas](merge_subject.sas) | [Read %merge_subject](https://github.com/datastep-labs/sapling-sas/blob/main/macros/merge_subject.sas#L84) | Copies variables from a data set with one row per subject to every row of that subject, matched by USUBJID. |
| [param_wide.sas](param_wide.sas) | [Read %param_wide](https://github.com/datastep-labs/sapling-sas/blob/main/macros/param_wide.sas#L79) | Returns the values of several parameters side by side: one record per group, with the variables of each parameter. |
| [pick.sas](pick.sas) | [Read %pick](https://github.com/datastep-labs/sapling-sas/blob/main/macros/pick.sas#L130) | Gives each subject the value of its first or last record in another data set, as a new variable. |
| [pool.sas](pool.sas) | [Read %pool](https://github.com/datastep-labs/sapling-sas/blob/main/macros/pool.sas#L84) | Pools small groups, such as sites, into one group: a new variable that is the group, or the pooled value. |
| [relchange.sas](relchange.sas) | [Read %relchange](https://github.com/datastep-labs/sapling-sas/blob/main/macros/relchange.sas#L110) | Returns new records with the change from the record before, relative to the normal range, flagged in ANRIND. |
| [summarize.sas](summarize.sas) | [Read %summarize](https://github.com/datastep-labs/sapling-sas/blob/main/macros/summarize.sas#L90) | Gives each subject the sum, mean, largest or smallest value of a variable over its records in another data set. |
| [summarize_groups.sas](summarize_groups.sas) | [Read %summarize_groups](https://github.com/datastep-labs/sapling-sas/blob/main/macros/summarize_groups.sas#L70) | Returns one record per group with the sum, mean, largest or smallest value of each variable over the group. |
| [tte.sas](tte.sas) | [Read %tte](https://github.com/datastep-labs/sapling-sas/blob/main/macros/tte.sas#L220) | Returns one time-to-event parameter: for each subject the date of the first event, or else of the latest censoring. |
| [visits.sas](visits.sas) | [Read %visits](https://github.com/datastep-labs/sapling-sas/blob/main/macros/visits.sas#L88) | Gives each record its analysis visit, AVISIT and AVISITN, from the value of its variable VISIT. |
| [windows.sas](windows.sas) | [Read %windows](https://github.com/datastep-labs/sapling-sas/blob/main/macros/windows.sas#L94) | Puts each record into its analysis window by its study day, and gives it AVISIT, AVISITN and the window variables. |

## Statistics and tables

| Example | Definition | What the macro does |
|---|---|---|
| [adjust.sas](adjust.sas) | [Read %adjust](https://github.com/datastep-labs/sapling-sas/blob/main/macros/adjust.sas#L110) | Adds the adjusted p-values of a family of pairs of groups to a result: one row padj per pair. |
| [ancova.sas](ancova.sas) | [Read %ancova](https://github.com/datastep-labs/sapling-sas/blob/main/macros/ancova.sas#L118) | Returns the Type III p-value of one numeric term in a linear model, such as the test of a dose response (test = trt01pn): the test of one numeric term, not a comparison of the groups. |
| [anova.sas](anova.sas) | [Read %anova](https://github.com/datastep-labs/sapling-sas/blob/main/macros/anova.sas#L79) | Returns the p-value of the F test of a one-way analysis of variance of a variable between the groups. |
| [ard.sas](ard.sas) | [Read %ard](https://github.com/datastep-labs/sapling-sas/blob/main/macros/ard.sas#L87) | Writes every number of a table to a CSV file, the numbers file. |
| [chisq.sas](chisq.sas) | [Read %chisq](https://github.com/datastep-labs/sapling-sas/blob/main/macros/chisq.sas#L100) | Returns the p-value of the Pearson chi-square test of the groups against the categories of a response. |
| [cmh.sas](cmh.sas) | [Read %cmh](https://github.com/datastep-labs/sapling-sas/blob/main/macros/cmh.sas#L104) | Returns the p-value of the Cochran-Mantel-Haenszel test of the groups against the categories of a response, within strata. |
| [columns.sas](columns.sas) | [Read %columns](https://github.com/datastep-labs/sapling-sas/blob/main/macros/columns.sas#L123) | Returns the columns of a table: one row per column, with its N and the header that shows the N. |
| [cox.sas](cox.sas) | [Read %cox](https://github.com/datastep-labs/sapling-sas/blob/main/macros/cox.sas#L193) | Returns the hazard ratio of pairs of groups from a Cox proportional hazards model, with its confidence limits and p-value. |
| [csv.sas](csv.sas) | [Read %csv](https://github.com/datastep-labs/sapling-sas/blob/main/macros/csv.sas#L62) | Writes the records of a listing, or the numbers of a figure, to a CSV file. |
| [describe.sas](describe.sas) | [Read %describe](https://github.com/datastep-labs/sapling-sas/blob/main/macros/describe.sas#L146) | Returns the descriptive statistics of a numeric variable in each group: n, mean, SD, median, minimum and maximum. |
| [fisher.sas](fisher.sas) | [Read %fisher](https://github.com/datastep-labs/sapling-sas/blob/main/macros/fisher.sas#L94) | Returns the p-value of Fisher's exact test of the subjects with a record against the subjects without, between groups. |
| [freq.sas](freq.sas) | [Read %freq](https://github.com/datastep-labs/sapling-sas/blob/main/macros/freq.sas#L199) | Counts the subjects in each category and group, with their percent of the subjects of the group. |
| [interaction_genmod.sas](interaction_genmod.sas) | [Read %interaction_genmod](https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_genmod.sas#L105) | Returns the p-value of the treatment-by-subgroup interaction in a Poisson or negative binomial model of a count. |
| [interaction_glm.sas](interaction_glm.sas) | [Read %interaction_glm](https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_glm.sas#L97) | Returns the p-value of the treatment-by-subgroup interaction in a linear model of a continuous variable. |
| [interaction_logistic.sas](interaction_logistic.sas) | [Read %interaction_logistic](https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_logistic.sas#L97) | Returns the p-value of the treatment-by-subgroup interaction in a logistic regression of a response. |
| [interaction_phreg.sas](interaction_phreg.sas) | [Read %interaction_phreg](https://github.com/datastep-labs/sapling-sas/blob/main/macros/interaction_phreg.sas#L113) | Returns the p-value of the treatment-by-subgroup interaction in a Cox model of a time to an event. |
| [km.sas](km.sas) | [Read %km](https://github.com/datastep-labs/sapling-sas/blob/main/macros/km.sas#L170) | Returns the Kaplan-Meier summary of a time in each group: subjects, events, the median time and its confidence limits. |
| [layout.sas](layout.sas) | [Read %layout](https://github.com/datastep-labs/sapling-sas/blob/main/macros/layout.sas#L266) | Returns the display data set of a table: one row per printed line and one column per group. |
| [logistic.sas](logistic.sas) | [Read %logistic](https://github.com/datastep-labs/sapling-sas/blob/main/macros/logistic.sas#L145) | Returns the odds ratios of pairs of groups from a logistic regression, with their Wald confidence limits and p-values. |
| [logrank.sas](logrank.sas) | [Read %logrank](https://github.com/datastep-labs/sapling-sas/blob/main/macros/logrank.sas#L102) | Returns the p-value of the log-rank test that compares the time to an event between the groups. |
| [lsmeans.sas](lsmeans.sas) | [Read %lsmeans](https://github.com/datastep-labs/sapling-sas/blob/main/macros/lsmeans.sas#L170) | The ANCOVA of the groups: returns the differences of the LS means of pairs of groups in a linear model, with confidence limits and p-values. |
| [mmrm.sas](mmrm.sas) | [Read %mmrm](https://github.com/datastep-labs/sapling-sas/blob/main/macros/mmrm.sas#L167) | Returns the differences of the LS means of pairs of groups at one visit from a repeated measures mixed model. |
| [proportion.sas](proportion.sas) | [Read %proportion](https://github.com/datastep-labs/sapling-sas/blob/main/macros/proportion.sas#L116) | Returns the percent of subjects in each category and group, with its confidence interval by a method you name. |
| [rate.sas](rate.sas) | [Read %rate](https://github.com/datastep-labs/sapling-sas/blob/main/macros/rate.sas#L135) | Returns the exposure-adjusted incidence rate of each group, with its exact Poisson confidence limits. |
| [rateratio.sas](rateratio.sas) | [Read %rateratio](https://github.com/datastep-labs/sapling-sas/blob/main/macros/rateratio.sas#L138) | Returns the rate ratios of pairs of groups from a Poisson or negative binomial model, with confidence limits and p-values. |
| [risk.sas](risk.sas) | [Read %risk](https://github.com/datastep-labs/sapling-sas/blob/main/macros/risk.sas#L198) | Returns the risk difference, relative risk or odds ratio of pairs of groups, with its confidence interval and p-value. |
| [table.sas](table.sas) | [Read %table](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table.sas#L108) | Makes a table from the stacked results in one call: %columns, %ard, %layout and %print, in that order. |
| [table_ae.sas](table_ae.sas) | [Read %table_ae](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_ae.sas#L167) | Makes a table of the subjects with adverse events by system organ class and preferred term in one call. |
| [table_model.sas](table_model.sas) | [Read %table_model](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_model.sas#L214) | Makes a table of a continuous endpoint in one call: descriptive statistics, and the LS means of a model. |
| [table_response.sas](table_response.sas) | [Read %table_response](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_response.sas#L179) | Makes a response table in one call: the responders in each group, and the comparisons of pairs of groups. |
| [table_shift.sas](table_shift.sas) | [Read %table_shift](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_shift.sas#L159) | Makes a shift table in one call: the subjects in each category at baseline against each category after baseline. |
| [table_summary.sas](table_summary.sas) | [Read %table_summary](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_summary.sas#L152) | Makes a summary table of the subjects in one call, such as demographics: one block per variable. |
| [table_tte.sas](table_tte.sas) | [Read %table_tte](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_tte.sas#L179) | Makes a time-to-event table in one call: the Kaplan-Meier summary, the log-rank test and the hazard ratios. |
| [table_visit.sas](table_visit.sas) | [Read %table_visit](https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_visit.sas#L161) | Makes a table of the descriptive statistics of each variable by group, parameter and visit in one call. |
| [termflags.sas](termflags.sas) | [Read %termflags](https://github.com/datastep-labs/sapling-sas/blob/main/macros/termflags.sas#L92) | Returns one record per subject and term, with a flag that says whether the subject has the term. |
| [ttest.sas](ttest.sas) | [Read %ttest](https://github.com/datastep-labs/sapling-sas/blob/main/macros/ttest.sas#L132) | Returns the difference of the means of each pair of groups, with its confidence limits and the t-test p-value. |
| [wilcoxon.sas](wilcoxon.sas) | [Read %wilcoxon](https://github.com/datastep-labs/sapling-sas/blob/main/macros/wilcoxon.sas#L128) | Returns the p-value of the Wilcoxon rank-sum test of each pair of groups, with the Hodges-Lehmann shift and its limits. |
| [worst.sas](worst.sas) | [Read %worst](https://github.com/datastep-labs/sapling-sas/blob/main/macros/worst.sas#L85) | Keeps the records of each subject at its worst level, such as the highest severity or toxicity grade. |

## Figures

| Example | Definition | What the macro does |
|---|---|---|
| [aeplot.sas](aeplot.sas) | [Read %aeplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/aeplot.sas#L144) | Draws the percent and risk difference of each adverse event as PNG and RTF files and returns the numbers drawn. |
| [barplot.sas](barplot.sas) | [Read %barplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/barplot.sas#L128) | Draws bars of the percent of each category by group as PNG and RTF files and returns the numbers drawn. |
| [boxplot.sas](boxplot.sas) | [Read %boxplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/boxplot.sas#L136) | Draws box plots of a variable in each group as PNG and RTF files and returns the numbers drawn. |
| [forestplot.sas](forestplot.sas) | [Read %forestplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/forestplot.sas#L147) | Draws a forest plot of estimates in subgroups as PNG and RTF files and returns the numbers drawn. |
| [kmplot.sas](kmplot.sas) | [Read %kmplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/kmplot.sas#L179) | Draws the Kaplan-Meier curve of each group as PNG and RTF files and returns the numbers drawn. |
| [lineplot.sas](lineplot.sas) | [Read %lineplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/lineplot.sas#L132) | Draws lines through given values, one line per group, as PNG and RTF files and returns the numbers drawn. |
| [meanplot.sas](meanplot.sas) | [Read %meanplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/meanplot.sas#L145) | Draws the mean or median of each group by visit as PNG and RTF files and returns the numbers drawn. |
| [profileplot.sas](profileplot.sas) | [Read %profileplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/profileplot.sas#L131) | Draws one line per subject through its values by visit as PNG and RTF files and returns the numbers drawn. |
| [scatterplot.sas](scatterplot.sas) | [Read %scatterplot](https://github.com/datastep-labs/sapling-sas/blob/main/macros/scatterplot.sas#L137) | Draws the values of two variables against each other as PNG and RTF files and returns the numbers drawn. |

## Output

| Example | Definition | What the macro does |
|---|---|---|
| [print.sas](print.sas) | [Read %print](https://github.com/datastep-labs/sapling-sas/blob/main/macros/print.sas#L150) | Prints a table or a listing with one PROC REPORT into an RTF file and a monospace listing file. |
| [stack.sas](stack.sas) | [Read %stack](https://github.com/datastep-labs/sapling-sas/blob/main/macros/stack.sas#L93) | Stacks results one under another into one table, a block per result, in the order given. |
