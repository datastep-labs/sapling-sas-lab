/* PROGRAM   09_t14_2_1.sas
   book      Sapling SAS macros, chapter 9: the table pattern
   purpose   Table 14.2.1 Demographic Characteristics of the safety population
   inputs    ADaM: ADSL (06_adsl.sas)
   outputs   out/tlf/t14_2_1.rtf and .lst, out/ard/t14_2_1.csv
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=t14_2_1)

/* Safety population: one row per subject */
PROC SORT DATA=adam.adsl OUT=adsl;
  WHERE saffl = 'Y';
  BY usubjid;
RUN;

/* One call for each block of the table */
%describe(data=adsl, var=age, by=trt01a, total=yes, label="Age (years)", out=t14_2_1_age_summ)
%freq(
    data   = adsl
  , var    = agegr1
  , by     = trt01a
  , levels = agegr1 '18-64' '>64'
  , total  = yes
  , label  = "Age group (years)"
  , out    = t14_2_1_agegr_summ
)
%freq(data=adsl, var=sex, by=trt01a, total=yes, label="Sex", out=t14_2_1_sex_summ)
%freq(data=adsl, var=race, by=trt01a, total=yes, label="Race", out=t14_2_1_race_summ)

/* The blocks under each other, the columns with their N, every number, the rows as printed */
%stack(t14_2_1_age_summ t14_2_1_agegr_summ t14_2_1_sex_summ t14_2_1_race_summ, out=t14_2_1)
%columns(data=t14_2_1, n=adsl, var=trt01a, order=trt01an, total=yes, out=t14_2_1_cols)
%ard(data=t14_2_1, columns=t14_2_1_cols)

PROC FORMAT;
  VALUE $sexf 'F' = 'Female' 'M' = 'Male';
RUN;

%layout(
    data    = t14_2_1
  , columns = t14_2_1_cols
  , var     = trt01a
  , format  = sex $SEXF.
  , file    = &spl_out./tlf/t14_2_1
  , setup   = t14_2_1_print
  , out     = t14_2_1_display
)

TITLE1 "Table 14.2.1 Demographic Characteristics";
TITLE2 "Population: Safety population";
FOOTNOTE1 J=l "Program: 09_t14_2_1.sas   Output: T14_2_1";
%print(&t14_2_1_print.)
TITLE;
FOOTNOTE;
