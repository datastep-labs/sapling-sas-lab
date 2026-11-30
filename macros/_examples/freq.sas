/* The example of %freq, as in freq.sas: other examples use its results (%INCLUDE). */
* Counts each sex in each group and in the Total: n and the percent of the subjects of the group.;
%freq(
     data  = adsl
   , var   = sex
   , by    = trt01a
   , total = yes
   , label = "Sex"
   , out   = sex_freq
 )
* Counts subjects and events of each term under its class: the percent uses the N of denom=.;
%freq(
     data  = adae
   , denom = adsl
   , where = (trtemfl = 'Y')
   , var   = aebodsys aedecod
   , by    = trt01a
   , stats = n pct events
   , out   = teae
 )
* Counts the shift at Week 24 with planned levels: a level without a subject has a row of 0.;
%freq(
     data   = adlb
   , denom  = adsl
   , where  = (avisit = 'Week 24')
   , var    = paramcd bnrind anrind
   , by     = trt01a
   , levels = bnrind 'LOW' 'NORMAL' 'HIGH' anrind 'LOW' 'NORMAL' 'HIGH'
   , out    = shift
 )
* Keeps the terms that reach 5 percent in a group: AEDECODN ranks them, the most subjects first.;
%freq(
     data      = adae
   , denom     = adsl
   , where     = (trtemfl = 'Y')
   , var       = aedecod
   , by        = trt01a
   , threshold = 5
   , order     = frequency
   , out       = common
 )
* Adds sex as a second BY variable: the age groups of each group and sex, for a page per sex.;
%freq(
     data  = adsl
   , var   = agegr1
   , by    = trt01a sex
   , total = yes
   , label = "Age group"
   , out   = agegr_sex
 )
