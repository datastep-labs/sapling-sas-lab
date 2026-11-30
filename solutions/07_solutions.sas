/* PROGRAM   07_solutions.sas
   book      Sapling SAS macros, chapter 7: the solutions of the exercises
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;
LIBNAME adam "&spl_root./adam" ACCESS=READONLY;

/* Exercise 1: the percent change from baseline on the visits after baseline */
DATA advs_ex;
  SET adam.advs;
  IF avisitn > 0 AND NOT MISSING(chg) AND base NE 0 AND NOT MISSING(base) THEN pchg = 100 * chg / base;
RUN;
PROC MEANS DATA=advs_ex N NMISS MIN MEDIAN MEAN MAX MAXDEC=3;
  VAR pchg;
RUN;

/* Exercise 2: the lowest value after baseline of each subject and parameter */
%flag_first(
    data  = advs_ex
  , where = (avisitn > 0 AND NOT MISSING(aval))
  , by    = usubjid paramcd
  , order = aval adt
  , new   = aminfl
)
PROC FREQ DATA=advs_ex;
  TABLES aminfl;
RUN;

/* Exercise 3: the subjects with a record for the analysis at Week 24, SYSBP */
PROC FREQ DATA=adam.advs;
  WHERE paramcd = 'SYSBP' AND avisitn = 24 AND anl01fl = 'Y';
  TABLES trt01a;
RUN;
