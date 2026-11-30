/* PROGRAM   10_2_t14_7_1.sas
   book      Sapling SAS macros, chapter 10: the vital signs table
   purpose   Table 14.7.1 Systolic Blood Pressure by Visit: the value and the change from
             baseline at baseline, Week 8, 16 and 24
   inputs    ADaM: ADSL, ADVS (06_adsl.sas, 07_advs.sas)
   outputs   out/tlf/t14_7_1.rtf and .lst, out/ard/t14_7_1.csv
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=t14_7_1)

PROC SORT DATA=adam.adsl OUT=adsl;
  WHERE saffl = 'Y';
  BY usubjid;
RUN;

/* The analysed records of the systolic blood pressure at four visits */
DATA advs;
  SET adam.advs;
  WHERE saffl = 'Y' AND anl01fl = 'Y' AND paramcd = 'SYSBP' AND avisitn IN (0 8 16 24);
RUN;

%describe(
    data  = advs
  , var   = aval
  , by    = trt01a param avisit
  , keep  = avisitn
  , label = "Value"
  , out   = t14_7_1_aval_summ
)
%describe(
    data  = advs
  , where = (avisitn > 0)
  , var   = chg
  , by    = trt01a param avisit
  , keep  = avisitn
  , label = "Change from baseline"
  , out   = t14_7_1_chg_summ
)

%stack(t14_7_1_aval_summ t14_7_1_chg_summ, out=t14_7_1)
%columns(data=t14_7_1, n=adsl, var=trt01a, order=trt01an, out=t14_7_1_cols)
%ard(data=t14_7_1, columns=t14_7_1_cols)
%layout(
    data    = t14_7_1
  , columns = t14_7_1_cols
  , var     = trt01a
  , file    = &spl_out./tlf/t14_7_1
  , setup   = t14_7_1_print
  , out     = t14_7_1_display
)

TITLE1 "Table 14.7.1 Systolic Blood Pressure by Visit";
TITLE2 "Population: Safety population";
FOOTNOTE1 J=l "Program: 10_2_t14_7_1.sas   Output: T14_7_1";
%print(&t14_7_1_print.)
TITLE;
FOOTNOTE;
