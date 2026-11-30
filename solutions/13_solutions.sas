/* PROGRAM   13_solutions.sas
   book      Sapling SAS macros, chapter 13: the solutions of the exercises
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=part09)

PROC SORT DATA=adam.adsl OUT=adsl;
  WHERE saffl = 'Y';
  BY usubjid;
RUN;
%freq(data=adsl, by=trt01a, out=groups)
%columns(data=groups, n=adsl, var=trt01a, order=trt01an, out=f_cols)

PROC FORMAT;
  VALUE visit 0 = 'Base' 2 = 'Wk 2' 4 = 'Wk 4' 6 = 'Wk 6' 8 = 'Wk 8' 12 = 'Wk 12' 16 = 'Wk 16'
              20 = 'Wk 20' 24 = 'Wk 24' 26 = 'Wk 26';
RUN;

/* Exercise 1: the 95% confidence interval of the mean as the error bars */
TITLE1 "Figure 14.7.1 with the 95% confidence interval";
%meanplot(
    data    = adam.advs
  , columns = f_cols
  , where   = (saffl = 'Y' AND anl01fl = 'Y' AND paramcd = 'SYSBP' AND avisitn > 0)
  , y       = chg
  , x       = avisitn
  , by      = trt01a
  , error   = ci
  , xformat = VISIT.
  , ref     = 0
  , xlabel  = "Visit"
  , ylabel  = "Mean change (95% CI), mmHg"
  , file    = &spl_out./figures/f14_7_1_ci
  , width   = 8in
  , height  = 5in
  , out     = f14_7_1_ci
)

/* Exercise 2: both parameters, one panel each */
TITLE1 "Figure 14.7.3 Blood Pressure: Mean Change from Baseline by Visit";
%meanplot(
    data    = adam.advs
  , columns = f_cols
  , where   = (saffl = 'Y' AND anl01fl = 'Y' AND avisitn > 0)
  , y       = chg
  , x       = avisitn
  , by      = trt01a
  , panel   = param
  , xformat = VISIT.
  , ref     = 0
  , xlabel  = "Visit"
  , ylabel  = "Mean change (SE), mmHg"
  , file    = &spl_out./figures/f14_7_3
  , width   = 8in
  , height  = 7in
  , out     = f14_7_3
)
TITLE;

/* Exercise 3: the subjects behind the point of the placebo arm at Week 24 */
PROC PRINT DATA=f14_7_1_ci NOOBS;
  WHERE trt01a = 'Placebo' AND x = 24;
  VAR trt01a x y lower upper n;
RUN;
