/* The example of %chisq, as in chisq.sas: other examples use its results (%INCLUDE). */
* Tests sex across the groups: one row, the p value of the chi square test.;
%chisq(
     data  = adsl
   , var   = sex
   , by    = trt01a
   , label = "Sex"
   , out   = sex_chisq
 )
* Runs the exact test of the normal range within each parameter: one p value per parameter.;
%chisq(
     data   = adlb
   , where  = (avisit = 'Week 24')
   , var    = anrind
   , by     = trt01a
   , within = paramcd
   , exact  = yes
   , out    = nr_test
 )
