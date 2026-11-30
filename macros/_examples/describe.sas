/* The example of %describe, as in describe.sas: other examples use its results (%INCLUDE). */
* Summarizes age in each group and in the Total: n, mean, SD, median, minimum and maximum.;
%describe(
     data  = adsl
   , var   = age
   , by    = trt01a
   , total = yes
   , label = "Age (years)"
   , out   = age_describe
 )
* Uses three BY variables: one row per group, parameter, visit and statistic, with PARAM kept.;
%describe(
     data  = advs
   , where = (anl01fl = 'Y')
   , var   = aval
   , by    = trt01a paramcd avisit
   , keep  = param avisitn
   , out   = vs
 )
* Adds the SE, Q1 and Q3 and calls the Total All subjects: the rows keep the order of stats=.;
%describe(
     data  = advs
   , where = (paramcd = 'WEIGHT' AND ablfl = 'Y')
   , var   = aval
   , by    = trt01a
   , total = "All subjects"
   , stats = n mean sd se median q1 q3 min="XX.X" max="XX.X"
   , label = "Weight at baseline (kg)"
   , out   = wt_describe
 )
* Adds sex as a second BY variable: the rows of each group and sex, for a page per sex.;
%describe(
     data  = adsl
   , var   = age
   , by    = trt01a sex
   , total = yes
   , label = "Age (years)"
   , out   = age_sex
 )
