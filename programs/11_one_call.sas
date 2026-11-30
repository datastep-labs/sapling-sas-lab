/* PROGRAM   11_one_call.sas
   book      Sapling SAS macros, chapter 11: the one-call tables
   purpose   Table 14.2.1, 14.5.2 and 14.7.1 again, each in one call; the numbers of the one
             call against the numbers of the long program
   inputs    ADaM: ADSL, ADAE, ADVS; out/ard/t14_2_1.csv (09_t14_2_1.sas)
   outputs   out/tlf/t14_2_1_one, t14_5_2_one, t14_7_1_one (.rtf, .lst); out/ard/*_one.csv
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=one_call)

PROC FORMAT;
  VALUE $sexf 'F' = 'Female' 'M' = 'Male';
RUN;

/* Demography: # after a categorical variable; show=yes writes the long program in the log */
%table_summary(
    data   = adam.adsl
  , where  = (saffl = 'Y')
  , vars   = age agegr1# sex# race#
  , by     = trt01a
  , order  = trt01an
  , total  = yes
  , levels = agegr1 '18-64' '>64'
  , names  = age="Age (years)" agegr1="Age group (years)" sex="Sex" race="Race"
  , format = sex $SEXF.
  , show   = yes
  , file   = &spl_out./tlf/t14_2_1_one
)

/* Adverse events: the population from adsl= and pop=, the records from where= */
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
  , label     = "TEAE by system organ class and preferred term"
  , file      = &spl_out./tlf/t14_5_2_one
)

/* Vital signs by visit: chg only after baseline (post=) */
%table_visit(
    data  = adam.advs
  , adsl  = adam.adsl
  , pop   = (saffl = 'Y')
  , where = (anl01fl = 'Y' AND paramcd = 'SYSBP' AND avisitn IN (0 8 16 24))
  , vars  = aval chg
  , by    = trt01a
  , order = trt01an
  , keep  = param avisitn
  , post  = chg
  , names = aval="Value" chg="Change from baseline"
  , file  = &spl_out./tlf/t14_7_1_one
)

/* The numbers of the long program and of the one call: read both numbers files */
%MACRO read_ard(name=, into=);
  DATA &into.;
    INFILE "&spl_out./ard/&name..csv" DSD FIRSTOBS=2 TRUNCOVER LRECL=4000;
    LENGTH result stat $32 g1_value g2_value g3_value g4_value g5_value $200 raw $40 formatted $200;
    INPUT result stat g1_value g2_value g3_value g4_value g5_value raw formatted;
    value = INPUT(raw, ?? BEST32.);
  RUN;
%MEND read_ard;

%read_ard(name=t14_2_1, into=ard_long)
%read_ard(name=t14_2_1_one, into=ard_one)

PROC SORT DATA=ard_long (DROP=result); BY stat g1_value g2_value value; RUN;
PROC SORT DATA=ard_one (DROP=result); BY stat g1_value g2_value value; RUN;

TITLE "The numbers of Table 14.2.1: the long program against the one call";
PROC COMPARE BASE=ard_long COMPARE=ard_one;
  VAR value formatted;
RUN;
TITLE;
