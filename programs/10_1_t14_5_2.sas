/* PROGRAM   10_1_t14_5_2.sas
   book      Sapling SAS macros, chapter 10: the adverse event table
   purpose   Table 14.5.2 Treatment-Emergent Adverse Events by System Organ Class and Preferred
             Term, the terms of 5% or more of the subjects of an arm
   inputs    ADaM: ADSL, ADAE (06_adsl.sas, 08_adae.sas)
   outputs   out/tlf/t14_5_2.rtf and .lst, out/ard/t14_5_2.csv
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=t14_5_2)

/* Safety population: one row per subject; its treatment-emergent events */
PROC SORT DATA=adam.adsl OUT=adsl;
  WHERE saffl = 'Y';
  BY usubjid;
RUN;

DATA adae;
  SET adam.adae;
  WHERE saffl = 'Y' AND trtemfl = 'Y';
RUN;

/* Any event; the events by class and term, the most frequent first */
%freq(data=adae, denom=adsl, by=trt01a, label="Any TEAE", out=t14_5_2_any_summ)
%freq(
    data      = adae
  , denom     = adsl
  , var       = aebodsys aedecod
  , by        = trt01a
  , threshold = 5
  , order     = frequency
  , label     = "TEAE by system organ class and preferred term"
  , out       = t14_5_2_pt_summ
)

%stack(t14_5_2_any_summ t14_5_2_pt_summ, out=t14_5_2)
%columns(data=t14_5_2, n=adsl, var=trt01a, order=trt01an, out=t14_5_2_cols)
%ard(data=t14_5_2, columns=t14_5_2_cols)
%layout(
    data    = t14_5_2
  , columns = t14_5_2_cols
  , var     = trt01a
  , file    = &spl_out./tlf/t14_5_2
  , setup   = t14_5_2_print
  , out     = t14_5_2_display
)

TITLE1 "Table 14.5.2 Treatment-Emergent Adverse Events by System Organ Class and Preferred Term";
TITLE2 "Population: Safety population (terms of 5% or more of the subjects of an arm)";
FOOTNOTE1 J=l "Program: 10_1_t14_5_2.sas   Output: T14_5_2";
%print(&t14_5_2_print.)
TITLE;
FOOTNOTE;
