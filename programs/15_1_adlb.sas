/* PROGRAM   15_1_adlb.sas
   book      Sapling SAS macros, chapter 15 (capstone): ADLB and a shift table
   purpose   ADLB of the study CDISCPILOT01: the liver tests ALT and AST, one row per subject,
             parameter and record
   inputs    SDTM: LB; ADaM: ADSL (06_adsl.sas)
   outputs   adam.adlb
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

OPTIONS VALIDVARNAME=UPCASE;
LIBNAME sdtm "&spl_root./sdtm" ACCESS=READONLY;
LIBNAME adam "&spl_root./adam";

/* The records: two parameters */
DATA adlb;
  SET sdtm.lb (KEEP=studyid usubjid lbseq lbtestcd lbtest lbstresn lbstresu lbstnrlo lbstnrhi visitnum visit
                    lbdtc);
  WHERE lbtestcd IN ('ALT' 'AST');
RUN;

%merge_subject(data=adlb, from=adam.adsl, vars=trtsdt trt01a trt01an saffl)

/* The parameter, the value, the normal range and its category, the date and the study day */
DATA adlb;
  SET adlb;
  LENGTH paramcd $8 param $40 anrind $6;
  paramcd = lbtestcd;
       IF paramcd = 'ALT' THEN param = 'Alanine Aminotransferase (U/L)';
  ELSE IF paramcd = 'AST' THEN param = 'Aspartate Aminotransferase (U/L)';
  aval = lbstresn;
  a1lo = lbstnrlo;
  a1hi = lbstnrhi;
       IF MISSING(aval)                     THEN anrind = ' ';
  ELSE IF NOT MISSING(a1lo) AND aval < a1lo THEN anrind = 'LOW';
  ELSE IF NOT MISSING(a1hi) AND aval > a1hi THEN anrind = 'HIGH';
  ELSE                                           anrind = 'NORMAL';
  adt = INPUT(SUBSTR(lbdtc, 1, 10), ?? YYMMDD10.);
       IF NMISS(adt, trtsdt) > 0 THEN ady = .;
  ELSE IF adt >= trtsdt          THEN ady = adt - trtsdt + 1;
  ELSE                                ady = adt - trtsdt;
  FORMAT adt DATE9.;
RUN;

/* The analysis visit: the screening visit is the baseline visit */
%visits(
    data   = adlb
  , visits = "SCREENING 1" 0 "Baseline"
           # "WEEK 2"      2 "Week 2"
           # "WEEK 4"      4 "Week 4"
           # "WEEK 6"      6 "Week 6"
           # "WEEK 8"      8 "Week 8"
           # "WEEK 12"    12 "Week 12"
           # "WEEK 16"    16 "Week 16"
           # "WEEK 20"    20 "Week 20"
           # "WEEK 24"    24 "Week 24"
           # "WEEK 26"    26 "Week 26"
)

/* Baseline: the last record with a value on or before the first dose */
%flag_first(
    data  = adlb
  , where = (NOT MISSING(aval) AND NOT MISSING(adt) AND adt <= trtsdt)
  , by    = usubjid paramcd
  , order = adt lbseq
  , which = last
  , new   = ablfl
)
%baseline(data=adlb, value=aval, by=usubjid paramcd, new=base)
%baseline(data=adlb, value=anrind, by=usubjid paramcd, new=bnrind)

DATA adlb;
  SET adlb;
  IF avisitn > 0 AND NMISS(aval, base) = 0 THEN chg = aval - base;
RUN;

/* The record of each visit for the analysis: the last one with a value */
%flag_first(
    data  = adlb
  , where = (NOT MISSING(avisitn) AND NOT MISSING(aval))
  , by    = usubjid paramcd avisitn
  , order = adt lbseq
  , which = last
  , new   = anl01fl
)

DATA adam.adlb (LABEL='Laboratory Analysis Dataset');
  SET adlb;
RUN;

/* The checklist of the capstone */
PROC FREQ DATA=adam.adlb;
  TABLES paramcd ablfl avisit / MISSING;
  TABLES ablfl * bnrind / LIST MISSING;
RUN;
