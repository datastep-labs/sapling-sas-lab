/* PROGRAM   15_2_t14_6_1.sas
   book      Sapling SAS macros, chapter 15 (capstone): ADLB and a shift table
   purpose   Table 14.6.1 Shift of the Normal Range Category from Baseline to Week 24
   inputs    ADaM: ADSL, ADLB (06_adsl.sas, 15_1_adlb.sas)
   outputs   out/tlf/t14_6_1.rtf and .lst, out/ard/t14_6_1.csv
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

%study(CDISCPILOT01, program=t14_6_1)

PROC SORT DATA=adam.adsl OUT=adsl;
  WHERE saffl = 'Y';
  BY usubjid;
RUN;

/* The analysed records at Week 24 */
DATA adlb;
  SET adam.adlb;
  WHERE saffl = 'Y' AND anl01fl = 'Y' AND avisitn = 24;
RUN;

/* levels= plans the categories and their order */
%freq(
    data   = adlb
  , var    = param bnrind anrind
  , by     = trt01a
  , levels = bnrind 'LOW' 'NORMAL' 'HIGH' anrind 'LOW' 'NORMAL' 'HIGH'
  , label  = "Shift from baseline to Week 24"
  , out    = t14_6_1_shift
)
%stack(t14_6_1_shift, out=t14_6_1)
%columns(data=t14_6_1, n=adsl, var=trt01a, order=trt01an, out=t14_6_1_cols)
%ard(data=t14_6_1, columns=t14_6_1_cols)
%layout(
    data    = t14_6_1
  , columns = t14_6_1_cols
  , var     = trt01a
  , file    = &spl_out./tlf/t14_6_1
  , setup   = t14_6_1_print
  , out     = t14_6_1_display
)

TITLE1 "Table 14.6.1 Shift of the Normal Range Category from Baseline to Week 24";
TITLE2 "Population: Safety population";
FOOTNOTE1 J=l "Percent of the subjects with a value at Week 24.";
%print(&t14_6_1_print.)
TITLE;
FOOTNOTE;
