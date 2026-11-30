/* PROGRAM   11_solutions.sas
   book      Sapling SAS macros, chapter 11: the solutions of the exercises
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=part07)

/* Exercise 1: the long program of %table_ae in a file, to go on from it by hand */
%table_ae(
    data      = adam.adae
  , adsl      = adam.adsl
  , pop       = (saffl = 'Y')
  , where     = (trtemfl = 'Y')
  , var       = aebodsys aedecod
  , by        = trt01a
  , order     = trt01an
  , sort      = frequency
  , threshold = 5
  , name      = t14_5_2_show
  , show      = &spl_root./out/t14_5_2_show.sas
)
DATA _NULL_;
  INFILE "&spl_root./out/t14_5_2_show.sas" END=eof;
  INPUT;
  IF eof THEN PUT 'The long program has ' _N_ 'lines.';
RUN;

/* Exercise 2: change the display data set, then print it again from its setup */
PROC FORMAT;
  VALUE $sexf 'F' = 'Female' 'M' = 'Male';
RUN;
%table_summary(
    data   = adam.adsl
  , where  = (saffl = 'Y')
  , vars   = age sex#
  , by     = trt01a
  , order  = trt01an
  , format = sex $SEXF.
  , name   = t_short
)
DATA t_short_display;
  SET t_short_display;
  IF STRIP(row) = 'Mean (SD)' THEN row = '  Mean (standard deviation)';
RUN;
TITLE1 "Age and sex, the label of a row changed";
%print(&t_short_print., file=&spl_out./tlf/t_short)
TITLE;
