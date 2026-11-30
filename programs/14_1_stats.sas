/* PROGRAM   14_1_stats.sas
   book      Sapling SAS macros, chapter 14: statistics
   purpose   Table 14.2.2 the demography with the tests of the groups (%anova, %chisq);
             Table 14.7.2 the change of the systolic blood pressure at Week 24: ANCOVA
             (%lsmeans, %ancova) and the mixed model for repeated measures (%mmrm);
             Table 14.5.3 the adverse events with Fisher's exact test of each term (%fisher);
             Table 14.5.4 the time to the first adverse event in one call (%table_tte)
   inputs    ADaM: ADSL, ADVS, ADAE, ADTTE (13_figures.sas)
   outputs   out/tlf/t14_2_2, t14_7_2, t14_5_3, t14_5_4 (.rtf, .lst); out/ard/*.csv
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=stats)

PROC SORT DATA=adam.adsl OUT=adsl;
  WHERE saffl = 'Y';
  BY usubjid;
RUN;

PROC FORMAT;
  VALUE $sexf 'F' = 'Female' 'M' = 'Male';
RUN;

/* Table 14.2.2: each block with its test; a p-value of all groups prints in the column All groups */
%describe(data=adsl, var=age, by=trt01a, label="Age (years)", out=t14_2_2_age_summ)
%anova(data=adsl, var=age, by=trt01a, label="Age (years)", out=t14_2_2_age_test)
%freq(data=adsl, var=sex, by=trt01a, label="Sex", out=t14_2_2_sex_summ)
%chisq(data=adsl, var=sex, by=trt01a, label="Sex", out=t14_2_2_sex_test)

%stack(t14_2_2_age_summ t14_2_2_age_test t14_2_2_sex_summ t14_2_2_sex_test, out=t14_2_2)
%columns(data=t14_2_2, n=adsl, var=trt01a, order=trt01an, out=t14_2_2_cols)
%ard(data=t14_2_2, columns=t14_2_2_cols, file=t14_2_2)
%layout(
    data    = t14_2_2
  , columns = t14_2_2_cols
  , var     = trt01a
  , format  = sex $SEXF.
  , file    = &spl_out./tlf/t14_2_2
  , setup   = t14_2_2_print
  , out     = t14_2_2_display
)
TITLE1 "Table 14.2.2 Age and Sex, with the Tests of the Treatment Groups";
TITLE2 "Population: Safety population";
FOOTNOTE1 J=l "Age: one-way analysis of variance. Sex: Pearson chi-square test.";
%print(&t14_2_2_print.)

/* Table 14.7.2: the change at Week 24; one record per subject (the analysed record) */
DATA advs;
  SET adam.advs;
  WHERE saffl = 'Y' AND anl01fl = 'Y' AND paramcd = 'SYSBP';
RUN;

%describe(
    data  = advs
  , where = (avisitn = 24)
  , var   = chg
  , by    = trt01a
  , label = "Change from baseline at Week 24"
  , out   = t14_7_2_chg_summ
)
%lsmeans(
    data   = advs
  , where  = (avisitn = 24 AND NOT MISSING(base))
  , var    = chg
  , by     = trt01a
  , covars = base
  , pairs  = "Xanomeline Low Dose"  "Placebo"
           # "Xanomeline High Dose" "Placebo"
  , order  = trt01an
  , stats  = lsmean="XX.X" lsmean_se="XX.XX" diff="XX.X" diff_se="XX.XX" lcl="XX.X" ucl="XX.X"
             pval="X.XXX"
  , label  = "ANCOVA: change at Week 24, adjusted for baseline"
  , out    = t14_7_2_ancova
)
%ancova(
    data   = advs
  , where  = (avisitn = 24 AND NOT MISSING(base))
  , var    = chg
  , covars = base
  , test   = trt01an
  , label  = "Dose response (the dose as a number)"
  , out    = t14_7_2_dose
)
%mmrm(
    data     = advs
  , where    = (avisitn IN (2 4 6 8 12 16 20 24) AND NOT MISSING(chg) AND NOT MISSING(base))
  , var      = chg
  , by       = trt01a
  , visit    = avisit
  , at       = "Week 24"
  , class    = avisit
  , model    = base trt01a avisit trt01a*avisit
  , type     = un
  , fallback = toep cs
  , pairs    = "Xanomeline Low Dose"  "Placebo"
             # "Xanomeline High Dose" "Placebo"
  , order    = trt01an
  , label    = "MMRM: change at Week 24, all visits after baseline"
  , out      = t14_7_2_mmrm
)

%stack(t14_7_2_chg_summ t14_7_2_ancova t14_7_2_dose t14_7_2_mmrm, out=t14_7_2)
%columns(data=t14_7_2, n=adsl, var=trt01a, order=trt01an, out=t14_7_2_cols)
%ard(data=t14_7_2, columns=t14_7_2_cols, file=t14_7_2)
%layout(
    data    = t14_7_2
  , columns = t14_7_2_cols
  , var     = trt01a
  , file    = &spl_out./tlf/t14_7_2
  , setup   = t14_7_2_print
  , out     = t14_7_2_display
)
TITLE1 "Table 14.7.2 Systolic Blood Pressure: Change from Baseline at Week 24";
TITLE2 "Population: Safety population, the subjects with a value at Week 24";
FOOTNOTE1 J=l "ANCOVA: PROC MIXED, the change on the treatment and the baseline value.";
FOOTNOTE2 J=l "MMRM: PROC MIXED, REPEATED, unstructured covariance, between-within degrees of freedom.";
%print(&t14_7_2_print.)

/* Table 14.5.3: the adverse events of 5% or more, with Fisher's exact test of each term */
DATA adae;
  SET adam.adae;
  WHERE saffl = 'Y' AND trtemfl = 'Y';
RUN;

%freq(
    data      = adae
  , denom     = adsl
  , var       = aedecod
  , by        = trt01a
  , threshold = 10
  , order     = frequency
  , label     = "Preferred term (10% or more of the subjects of an arm)"
  , out       = t14_5_3_pt_summ
)
/* the terms of the table, as a list in quotes for the WHERE of the test */
DATA _NULL_;
  SET t14_5_3_pt_summ END=eof;
  WHERE stat = 'n' AND trt01a = 'Placebo';
  LENGTH list $2000;
  RETAIN list;
  list = CATX(' ', list, QUOTE(STRIP(aedecod)));
  IF eof THEN CALL SYMPUTX('terms', list);
RUN;
%fisher(
    data   = adae
  , denom  = adsl
  , where  = (aedecod IN (&terms.))
  , by     = trt01a
  , within = aedecod
  , label  = "Preferred term (10% or more of the subjects of an arm)"
  , out    = t14_5_3_pt_test
)

%stack(t14_5_3_pt_summ t14_5_3_pt_test, out=t14_5_3)
%columns(data=t14_5_3, n=adsl, var=trt01a, order=trt01an, out=t14_5_3_cols)
%ard(data=t14_5_3, columns=t14_5_3_cols, file=t14_5_3)
%layout(
    data    = t14_5_3
  , columns = t14_5_3_cols
  , var     = trt01a
  , file    = &spl_out./tlf/t14_5_3
  , setup   = t14_5_3_print
  , out     = t14_5_3_display
)
TITLE1 "Table 14.5.3 Treatment-Emergent Adverse Events of 10% or More, with Fisher's Exact Test";
TITLE2 "Population: Safety population";
FOOTNOTE1 J=l "All groups: Fisher's exact test of the subjects with the term against those without.";
%print(&t14_5_3_print.)

/* Table 14.5.4: Kaplan-Meier, the log-rank test and the hazard ratios in one call */
TITLE1 "Table 14.5.4 Time to the First Treatment-Emergent Adverse Event";
TITLE2 "Population: Safety population with a last dose";
FOOTNOTE1 J=l "Hazard ratio: Cox model, Efron ties. Median: Brookmeyer-Crowley limits.";
%table_tte(
    data  = adam.adtte
  , where = (paramcd = 'TTAE')
  , by    = trt01a
  , order = trt01an
  , pairs = "Xanomeline Low Dose"  "Placebo"
          # "Xanomeline High Dose" "Placebo"
  , file  = &spl_out./tlf/t14_5_4
)
TITLE;
FOOTNOTE;
