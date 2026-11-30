/* PROGRAM   06_solutions.sas
   book      Sapling SAS macros, chapter 6: the solutions of the exercises
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;
LIBNAME sdtm "&spl_root./sdtm" ACCESS=READONLY;
LIBNAME adam "&spl_root./adam" ACCESS=READONLY;

/* Exercise 1: COMPLFL, Y for a subject with a record COMPLETED in DS, else N */
DATA adsl_ex;
  SET adam.adsl;
RUN;
%flag_if_any(data=adsl_ex, from=sdtm.ds, where=(dsdecod = 'COMPLETED'), new=complfl)
PROC FREQ DATA=adsl_ex;
  TABLES complfl;
RUN;

/* Exercise 2: keep the work data sets of %pick and look at them */
DATA ex_end;
  SET sdtm.ex;
  exendt = INPUT(exendtc, ?? YYMMDD10.);
  IF NOT MISSING(exendt);
  FORMAT exendt DATE9.;
RUN;
%pick(data=adsl_ex, from=ex_end, value=exendt, order=exendt exseq, which=last, format=DATE9., new=lastdt, debug=yes)
PROC PRINT DATA=_pick_value (OBS=3) NOOBS;
RUN;

/* Exercise 3: the mean number of days on treatment, in the safety population */
%describe(data=adam.adsl, where=(saffl = 'Y'), var=trtdurd, by=trt01a, out=days)
PROC PRINT DATA=days NOOBS;
  WHERE stat = 'mean';
  VAR trt01a value text;
RUN;
