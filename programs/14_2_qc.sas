/* PROGRAM   14_2_qc.sas
   book      Sapling SAS macros, chapter 14: QC
   purpose   ADSL, ADVS and ADAE of the tutorial against the ADaM data sets of the pharmaverse
             (made by other programmers, in R): PROC COMPARE, and the cause of each difference;
             the numbers file of a table read back as data
   inputs    ADaM: ADSL, ADVS, ADAE; reference: ADSL, ADVS, ADAE; out/ard/t14_2_1.csv
   data      the public CDISC pilot study (pharmaversesdtm, pharmaverseadam): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

LIBNAME adam "&spl_root./adam" ACCESS=READONLY;
LIBNAME ref "&spl_root./reference" ACCESS=READONLY;

%MACRO compare_data(base=, compare=, id=);
  PROC SORT DATA=&base. OUT=_base; BY &id.; RUN;
  PROC SORT DATA=&compare. OUT=_compare; BY &id.; RUN;
  PROC COMPARE BASE=_base COMPARE=_compare LISTVAR NOVALUES;
    ID &id.;
  RUN;
%MEND compare_data;

/* ADSL: one row per subject on both sides */
TITLE "ADSL against the reference";
%compare_data(base=adam.adsl, compare=ref.adsl, id=usubjid)

/* ADVS: the reference has more records of a key; find them before the compare */
PROC SORT DATA=ref.advs OUT=ref_advs NODUPKEY DUPOUT=ref_twice; BY usubjid vsseq; RUN;
TITLE "ADVS: the records of the reference with a key that is there twice";
PROC FREQ DATA=ref_twice;
  TABLES avisit * dtype / LIST MISSING;
RUN;

/* the observed records only: no derived record (DTYPE blank) */
DATA ref_observed;
  SET ref.advs;
  WHERE MISSING(dtype);
RUN;
TITLE "ADVS against the observed records of the reference";
%compare_data(base=adam.advs, compare=ref_observed, id=usubjid vsseq)

/* the two analysis flags side by side, with the flag of the records on treatment */
PROC SORT DATA=adam.advs OUT=ours (KEEP=usubjid vsseq anl01fl); BY usubjid vsseq; RUN;
PROC SORT DATA=ref_observed OUT=theirs (KEEP=usubjid vsseq anl01fl ontrtfl RENAME=(anl01fl = ref_anl01fl));
  BY usubjid vsseq;
RUN;
DATA side;
  MERGE ours theirs;
  BY usubjid vsseq;
RUN;
TITLE "ADVS: our ANL01FL, the reference's ANL01FL and ONTRTFL";
PROC FREQ DATA=side;
  TABLES anl01fl * ref_anl01fl * ontrtfl / LIST MISSING;
RUN;

/* ADAE: the imputed start dates included */
TITLE "ADAE against the reference";
%compare_data(base=adam.adae, compare=ref.adae, id=usubjid aeseq)

/* the numbers file of a table is data: read it, find the mean age of the placebo group */
DATA ard;
  INFILE "&spl_root./out/ard/t14_2_1.csv" DSD FIRSTOBS=2 TRUNCOVER LRECL=4000;
  LENGTH result stat $32 g1_value g2_value g3_value g4_value g5_value $200 raw $40 formatted $200;
  INPUT result stat g1_value g2_value g3_value g4_value g5_value raw formatted;
  value = INPUT(raw, ?? BEST32.);
RUN;
TITLE "The mean age of the placebo group in the numbers file of Table 14.2.1";
PROC PRINT DATA=ard NOOBS;
  WHERE result = 'T14_2_1_AGE_SUMM' AND stat = 'mean';
  VAR result stat g1_value value formatted;
  FORMAT value 12.6;
RUN;
TITLE;
