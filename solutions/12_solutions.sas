/* PROGRAM   12_solutions.sas
   book      Sapling SAS macros, chapter 12: the solutions of the exercises
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=part08)

/* Exercise 1: the serious treatment-emergent events */
DATA l_serious;
  SET adam.adae;
  WHERE saffl = 'Y' AND trtemfl = 'Y' AND aeser = 'Y';
  KEEP trt01a trt01an usubjid aeseq aedecod astdt aesev;
RUN;
PROC SORT DATA=l_serious; BY trt01an usubjid astdt aeseq; RUN;
TITLE1 "Listing 14.5.2 Serious Treatment-Emergent Adverse Events";
%print(
    data  = l_serious
  , by    = trt01a usubjid
  , var   = aedecod astdt aesev
  , label = trt01a="Treatment" usubjid="Subject" aedecod="Preferred term" astdt="Start date" aesev="Severity"
  , file  = &spl_out./listings/l14_5_2
)

/* Exercise 2: the events of one subject on one page: together= */
DATA l_subject;
  SET adam.adae;
  WHERE saffl = 'Y' AND trtemfl = 'Y';
  KEEP trt01a trt01an usubjid aeseq aedecod astdt;
RUN;
PROC SORT DATA=l_subject; BY trt01an usubjid astdt aeseq; RUN;
TITLE1 "Listing 14.5.3 Treatment-Emergent Adverse Events, a subject on one page";
%print(
    data     = l_subject
  , by       = trt01a usubjid
  , var      = aedecod astdt
  , together = usubjid
  , rows     = 50
  , file     = &spl_out./listings/l14_5_3
)
TITLE;
