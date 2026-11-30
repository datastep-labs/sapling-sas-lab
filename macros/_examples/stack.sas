/* The example of %stack, as in stack.sas: other examples use its results (%INCLUDE). */
* Stacks four results in the order of the table: RESULT and ORD tell where each row came from.;
%stack(age_describe age_anova sex_freq sex_chisq, out=t14_2_1)
* Stacks the hazard ratios by sex and by age group, for one forest plot.;
%stack(hr_sex hr_age, out=hr_sub)
* Stacks age and the age groups by sex: the results of a table with a page per sex.;
%stack(age_sex agegr_sex, out=t14_1_1)
