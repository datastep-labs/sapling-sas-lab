/* The example of %lsmeans, as in lsmeans.sas: other examples use its results (%INCLUDE). */
* Gives the difference of the LS means of every pair at Week 12, adjusted for baseline and sex.;
%lsmeans(
     data   = advs
   , where  = (paramcd = 'SYSBP' AND avisit = 'Week 12' AND anl01fl = 'Y')
   , var    = chg
   , by     = trt01p
   , covars = base
   , class  = sex
   , pairs  = all
   , order  = trt01pn
   , out    = sbp_ls
 )
* Without class=sex, two pairs at a 90 percent level: High Dose -5.73 here, not -5.24 as above.;
%lsmeans(
     data   = advs
   , where  = (paramcd = 'SYSBP' AND avisit = 'Week 12' AND anl01fl = 'Y')
   , var    = chg
   , by     = trt01p
   , covars = base
   , pairs  = "Xanomeline High Dose" "Placebo"
            # "Xanomeline Low Dose"  "Placebo"
   , order  = trt01pn
   , level  = 0.90
   , stats  = lsmean lsmean_se diff lcl ucl pval
   , out    = sbp_ls90
 )
* Fits one model at each visit with within=avisit: High Dose against Placebo at Week 12 and 24.;
%lsmeans(
     data   = advs
   , where  = (paramcd = 'SYSBP' AND avisit IN ('Week 12' 'Week 24') AND anl01fl = 'Y')
   , var    = chg
   , by     = trt01p
   , within = avisit
   , covars = base
   , class  = sex
   , pairs  = "Xanomeline High Dose" "Placebo"
   , order  = trt01pn
   , out    = sbp_ls_vis
 )
