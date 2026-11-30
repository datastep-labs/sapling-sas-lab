/* PROGRAM   08_solutions.sas
   book      Sapling SAS macros, chapter 8: the solutions of the exercises
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;
LIBNAME adam "&spl_root./adam" ACCESS=READONLY;

/* Exercise 1: the first occurrence of each system organ class of a subject */
DATA adae_ex;
  SET adam.adae;
RUN;
%flag_first(data=adae_ex, where=(trtemfl = 'Y'), by=usubjid aebodsys, order=astdt aeseq, new=aoccsfl)
PROC FREQ DATA=adae_ex;
  TABLES aoccsfl;
RUN;

/* Exercise 2: the subjects with a serious treatment-emergent event in each arm */
%freq(
    data  = adam.adae
  , denom = adam.adsl(WHERE=(saffl = 'Y'))
  , where = (trtemfl = 'Y' AND aeser = 'Y')
  , by    = trt01a
  , out   = serious
)
PROC PRINT DATA=serious NOOBS;
  VAR trt01a stat value text;
RUN;

/* Exercise 3: each subject at its worst severity within each preferred term */
%worst(
    data   = adam.adae
  , where  = (trtemfl = 'Y')
  , var    = aesev
  , by     = aedecod
  , levels = 'MILD' 'MODERATE' 'SEVERE'
  , out    = by_term
)
