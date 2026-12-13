/* The example of %cox, as in cox.sas: other examples use its results (%INCLUDE). */
* Gives the hazard ratio of each pair, stratified by sex, with its limits and p value.;
%cox(
     data   = adttde
   , var    = aval
   , by     = trt01a
   , strata = sex
   , order  = trt01an
   , out    = ttde_hr
 )
* Gives the hazard ratio against Placebo for each sex: the rows carry SEX, for a forest plot.;
%cox(
     data   = adttde
   , var    = aval
   , by     = trt01a
   , within = sex
   , pairs  = "Xanomeline High Dose" "Placebo"
            # "Xanomeline Low Dose"  "Placebo"
   , out    = hr_sex
 )
* Gives the hazard ratio against Placebo for each age group.;
%cox(
     data   = adttde
   , var    = aval
   , by     = trt01a
   , within = agegr1
   , pairs  = "Xanomeline High Dose" "Placebo"
            # "Xanomeline Low Dose"  "Placebo"
   , out    = hr_age
 )
* Uses the Breslow ties, and as p value the log rank test of the two groups of each pair.;
%cox(
     data   = adttde
   , var    = aval
   , by     = trt01a
   , pairs  = "Xanomeline High Dose" "Placebo"
            # "Xanomeline Low Dose"  "Placebo"
   , ties   = breslow
   , pvalue = logrank
   , out    = ttde_hr_lr
 )
