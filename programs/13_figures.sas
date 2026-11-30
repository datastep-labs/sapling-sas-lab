/* PROGRAM   13_figures.sas
   book      Sapling SAS macros, chapter 13: figures
   purpose   Figure 14.7.1 the mean change of the systolic blood pressure by visit (%meanplot),
             Figure 14.7.2 its box plots (%boxplot), Figure 14.5.1 the subjects by the worst
             severity of their events (%barplot), Figure 14.5.2 the time to the first
             treatment-emergent adverse event (%tte, then %kmplot)
   inputs    ADaM: ADSL, ADVS, ADAE
   outputs   out/figures/f14_7_1, f14_7_2, f14_5_1, f14_5_2 (.png, .rtf); adam.adtte
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=figures)

/* The columns of the tables: the order of the groups and their colours in every figure */
PROC SORT DATA=adam.adsl OUT=adsl;
  WHERE saffl = 'Y';
  BY usubjid;
RUN;
%freq(data=adsl, by=trt01a, out=groups)
%columns(data=groups, n=adsl, var=trt01a, order=trt01an, out=f_cols)

/* The visits as the ticks of the x axis */
PROC FORMAT;
  VALUE visit 0 = 'Base' 2 = 'Wk 2' 4 = 'Wk 4' 6 = 'Wk 6' 8 = 'Wk 8' 12 = 'Wk 12' 16 = 'Wk 16'
              20 = 'Wk 20' 24 = 'Wk 24' 26 = 'Wk 26';
RUN;

/* Figure 14.7.1: the mean change and its standard error by visit, the n under the axis */
TITLE1 "Figure 14.7.1 Systolic Blood Pressure: Mean Change from Baseline by Visit";
TITLE2 "Population: Safety population";
%meanplot(
    data    = adam.advs
  , columns = f_cols
  , where   = (saffl = 'Y' AND anl01fl = 'Y' AND paramcd = 'SYSBP' AND avisitn > 0)
  , y       = chg
  , x       = avisitn
  , by      = trt01a
  , ntable  = yes
  , xformat = VISIT.
  , ref     = 0
  , xlabel  = "Visit"
  , ylabel  = "Mean change (SE), mmHg"
  , file    = &spl_out./figures/f14_7_1
  , width   = 8in
  , height  = 5in
  , out     = f14_7_1
)

/* Figure 14.7.2: the box plots of the same change at Week 8, 16 and 24 */
TITLE1 "Figure 14.7.2 Systolic Blood Pressure: Change from Baseline at Week 8, 16 and 24";
%boxplot(
    data    = adam.advs
  , columns = f_cols
  , where   = (saffl = 'Y' AND anl01fl = 'Y' AND paramcd = 'SYSBP' AND avisitn IN (8 16 24))
  , y       = chg
  , x       = avisitn
  , by      = trt01a
  , xformat = VISIT.
  , ref     = 0
  , ylabel  = "Change from baseline (mmHg)"
  , file    = &spl_out./figures/f14_7_2
  , out     = f14_7_2
)

/* Figure 14.5.1: the subjects by the worst severity of their events */
%worst(
    data   = adam.adae
  , where  = (saffl = 'Y' AND trtemfl = 'Y')
  , var    = aesev
  , levels = 'MILD' 'MODERATE' 'SEVERE'
  , out    = ae_worst
)
TITLE1 "Figure 14.5.1 Subjects by the Worst Severity of Their Treatment-Emergent Adverse Events";
%barplot(
    data    = ae_worst
  , columns = f_cols
  , denom   = adsl
  , var     = aesev
  , by      = trt01a
  , xlabel  = "Worst severity"
  , file    = &spl_out./figures/f14_5_1
  , out     = f14_5_1
)

/* Figure 14.5.2: ADTTE with one parameter, the time to the first treatment-emergent adverse
   event; the at-risk period from the first dose to 30 days after the last dose */
DATA subjects;
  SET adsl;
  WHERE NOT MISSING(trtedt);
  cutdt = trtedt + 30;
  FORMAT cutdt DATE9.;
  KEEP studyid usubjid trt01a trt01an saffl trtsdt trtedt cutdt;
RUN;

%tte(
    subjects   = subjects
  , events     = adam.adae
  , event      = (trtemfl = 'Y')
  , date       = astdt
  , start      = trtsdt
  , end        = cutdt
  , seq        = aeseq
  , end_desc   = "Last dose + 30 days"
  , event_desc = "Treatment-emergent adverse event"
  , source     = "ADAE"
  , paramcd    = "TTAE"
  , out        = adtte
)

LIBNAME adamw "&spl_root./adam";
DATA adamw.adtte (LABEL='Time-to-Event Analysis Dataset');
  SET adtte;
  LENGTH param $60;
  param = 'Time to first treatment-emergent adverse event (days)';
RUN;
LIBNAME adamw CLEAR;

TITLE1 "Figure 14.5.2 Time to the First Treatment-Emergent Adverse Event";
%kmplot(
    data    = adtte
  , columns = f_cols
  , time    = aval
  , cnsr    = cnsr
  , by      = trt01a
  , median  = yes
  , xlabel  = "Days since the first dose"
  , ylabel  = "Subjects without an event (%)"
  , file    = &spl_out./figures/f14_5_2
  , out     = f14_5_2
)
TITLE;

/* Every figure writes the numbers it draws: the means of Figure 14.7.1 at Week 24 */
PROC PRINT DATA=f14_7_1 NOOBS;
  WHERE x = 24;
  VAR trt01a x y lower upper n;
RUN;

PROC FREQ DATA=adtte;
  TABLES trt01a * cnsr / NOPERCENT NOCOL NOROW;
RUN;
