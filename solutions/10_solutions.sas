/* PROGRAM   10_solutions.sas
   book      Sapling SAS macros, chapter 10: the solutions of the exercises
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=t14_5_2_ex)

PROC SORT DATA=adam.adsl OUT=adsl;
  WHERE saffl = 'Y';
  BY usubjid;
RUN;
DATA adae;
  SET adam.adae;
  WHERE saffl = 'Y' AND trtemfl = 'Y';
RUN;

/* Exercise 1: a block "Any serious TEAE" after "Any TEAE" */
%freq(data=adae, denom=adsl, by=trt01a, label="Any TEAE", out=any_summ)
%freq(data=adae, denom=adsl, where=(aeser = 'Y'), by=trt01a, label="Any serious TEAE", out=ser_summ)
%stack(any_summ ser_summ, out=t14_5_2_ex)
TITLE1 "Table 14.5.2 with serious events";
%table(data=t14_5_2_ex, n=adsl, var=trt01a, order=trt01an, file=&spl_out./tlf/t14_5_2_ex)
TITLE;

/* Exercise 2: the diastolic blood pressure by visit: the means of the values */
DATA dbp;
  SET adam.advs;
  WHERE saffl = 'Y' AND anl01fl = 'Y' AND paramcd = 'DIABP' AND avisitn IN (0 8 16 24);
RUN;
%describe(data=dbp, var=aval, by=trt01a param avisit, keep=avisitn, label="Value", out=dbp_aval)
PROC PRINT DATA=dbp_aval NOOBS;
  WHERE stat = 'mean';
  VAR trt01a avisit text;
RUN;
