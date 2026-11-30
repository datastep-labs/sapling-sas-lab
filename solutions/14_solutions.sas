/* PROGRAM   14_solutions.sas
   book      Sapling SAS macros, chapter 14: the solutions of the exercises
   data      the public CDISC pilot study (pharmaversesdtm, pharmaverseadam): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=part10)
LIBNAME ref "&spl_root./reference" ACCESS=READONLY;

DATA w24;
  SET adam.advs;
  WHERE saffl = 'Y' AND anl01fl = 'Y' AND paramcd = 'SYSBP' AND avisitn = 24;
RUN;

/* Exercise 1: the t-test of the change at Week 24, each arm against placebo */
%ttest(
    data  = w24
  , var   = chg
  , by    = trt01a
  , pairs = "Xanomeline Low Dose"  "Placebo"
          # "Xanomeline High Dose" "Placebo"
  , order = trt01an
  , out   = w24_t
)
PROC PRINT DATA=w24_t NOOBS;
  VAR trt01a versus stat value text;
RUN;

/* Exercise 2: the Wilcoxon rank-sum test of the same change */
%wilcoxon(
    data  = w24
  , var   = chg
  , by    = trt01a
  , pairs = "Xanomeline Low Dose"  "Placebo"
          # "Xanomeline High Dose" "Placebo"
  , order = trt01an
  , out   = w24_w
)
PROC PRINT DATA=w24_w NOOBS;
  VAR trt01a versus stat value text;
RUN;

/* Exercise 3: the age group with 65 as the limit, against the reference */
DATA adsl_65;
  SET adam.adsl;
       IF 18 <= age <= 65 THEN agegr1 = '18-64';
  ELSE IF age > 65        THEN agegr1 = '>64';
RUN;
PROC SORT DATA=adsl_65; BY usubjid; RUN;
PROC SORT DATA=ref.adsl OUT=ref_adsl; BY usubjid; RUN;
PROC COMPARE BASE=adsl_65 COMPARE=ref_adsl NOVALUES;
  ID usubjid;
  VAR agegr1;
RUN;
PROC FREQ DATA=adam.adsl;
  WHERE age = 65;
  TABLES age;
RUN;
