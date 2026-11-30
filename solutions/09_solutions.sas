/* PROGRAM   09_solutions.sas
   book      Sapling SAS macros, chapter 9: the solutions of the exercises
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=t14_2_1_ex)

PROC SORT DATA=adam.adsl OUT=adsl;
  WHERE saffl = 'Y';
  BY usubjid;
RUN;

PROC FORMAT;
  VALUE $sexf 'F' = 'Female' 'M' = 'Male';
RUN;

/* Exercise 1: a block for the ethnicity after the race */
%describe(data=adsl, var=age, by=trt01a, total=yes, label="Age (years)", out=age_summ)
%freq(data=adsl, var=sex, by=trt01a, total=yes, label="Sex", out=sex_summ)
%freq(data=adsl, var=race, by=trt01a, total=yes, label="Race", out=race_summ)
%freq(data=adsl, var=ethnic, by=trt01a, total=yes, label="Ethnicity", out=eth_summ)
%stack(age_summ sex_summ race_summ eth_summ, out=t14_2_1_ex)
%table(
    data   = t14_2_1_ex
  , n      = adsl
  , var    = trt01a
  , order  = trt01an
  , total  = yes
  , format = sex $SEXF.
  , file   = &spl_out./tlf/t14_2_1_ex
)

/* Exercise 2: the age block with the quartiles */
%describe(
    data  = adsl
  , var   = age
  , by    = trt01a
  , stats = n="XX" mean="XX.X" sd="XX.XX" q1="XX.X" median="XX.X" q3="XX.X"
  , label = "Age (years)"
  , out   = age_q
)
PROC PRINT DATA=age_q NOOBS;
  WHERE trt01a = 'Placebo';
  VAR stat value text;
RUN;

/* Exercise 3: the female subjects of the Total column, in the numbers file */
DATA ard;
  INFILE "&spl_out./ard/t14_2_1.csv" DSD FIRSTOBS=2 TRUNCOVER LRECL=4000;
  LENGTH result stat $32 g1_value g2_value g3_value g4_value g5_value $200 raw $40 formatted $200;
  INPUT result stat g1_value g2_value g3_value g4_value g5_value raw formatted;
RUN;
PROC PRINT DATA=ard NOOBS;
  WHERE result = 'T14_2_1_SEX_SUMM' AND g1_value = 'Total' AND g2_value = 'F' AND stat = 'n';
  VAR result stat g1_value g2_value raw;
RUN;
