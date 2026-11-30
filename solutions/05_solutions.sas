/* PROGRAM   05_solutions.sas
   book      Sapling SAS macros, chapter 5: the solutions of the exercises
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;
LIBNAME sdtm "&spl_root./sdtm" ACCESS=READONLY;

/* Exercise 1: the records of AE by severity */
PROC FREQ DATA=sdtm.ae;
  TABLES aesev;
RUN;

/* Exercise 2: the three oldest subjects of the arm Placebo */
PROC SORT DATA=sdtm.dm (KEEP=usubjid age arm) OUT=placebo;
  WHERE arm = 'Placebo';
  BY DESCENDING age usubjid;
RUN;
PROC PRINT DATA=placebo (OBS=3) NOOBS;
RUN;

/* Exercise 3: each test of VS: the records, the missing results, the mean */
PROC MEANS DATA=sdtm.vs N NMISS MEAN MAXDEC=2;
  CLASS vstestcd;
  VAR vsstresn;
RUN;
