/* PROGRAM   07_advs.sas
   book      Sapling SAS macros, chapter 7: ADVS
   purpose   ADVS of the study CDISCPILOT01: one row per subject, parameter and record;
             systolic and diastolic blood pressure after the subject lay down for 5 minutes
   inputs    SDTM: VS; ADaM: ADSL (06_adsl.sas)
   outputs   adam.advs
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

OPTIONS VALIDVARNAME=UPCASE;
LIBNAME sdtm "&spl_root./sdtm" ACCESS=READONLY;
LIBNAME adam "&spl_root./adam";

/* The records: two parameters, one time point */
DATA advs;
  SET sdtm.vs (KEEP=studyid usubjid vsseq vstestcd vstest vsstresn vsstresu visitnum visit vsdtc vstptnum);
  WHERE vstestcd IN ('SYSBP' 'DIABP') AND vstptnum = 815;
  DROP vstptnum;
RUN;

/* The variables of the subject */
%merge_subject(data=advs, from=adam.adsl, vars=trtsdt trt01a trt01an saffl)

/* The parameter, the value, the date and the study day */
DATA advs;
  SET advs;
  LENGTH paramcd $8 param $40;
  paramcd = vstestcd;
       IF paramcd = 'SYSBP' THEN param = 'Systolic Blood Pressure (mmHg)';
  ELSE IF paramcd = 'DIABP' THEN param = 'Diastolic Blood Pressure (mmHg)';
  aval = vsstresn;
  adt  = INPUT(vsdtc, ?? YYMMDD10.);
       IF NMISS(adt, trtsdt) > 0 THEN ady = .;
  ELSE IF adt >= trtsdt          THEN ady = adt - trtsdt + 1;
  ELSE                                ady = adt - trtsdt;
  FORMAT adt DATE9.;
RUN;

/* The analysis visit from the visit of the record */
%visits(
    data   = advs
  , visits = "BASELINE" 0 "Baseline"
           # "WEEK 2"   2 "Week 2"
           # "WEEK 4"   4 "Week 4"
           # "WEEK 6"   6 "Week 6"
           # "WEEK 8"   8 "Week 8"
           # "WEEK 12" 12 "Week 12"
           # "WEEK 16" 16 "Week 16"
           # "WEEK 20" 20 "Week 20"
           # "WEEK 24" 24 "Week 24"
           # "WEEK 26" 26 "Week 26"
)

/* Baseline: the last record with a value on or before the first dose */
%flag_first(
    data  = advs
  , where = (NOT MISSING(aval) AND NOT MISSING(adt) AND adt <= trtsdt)
  , by    = usubjid paramcd
  , order = adt vsseq
  , which = last
  , new   = ablfl
)
%baseline(data=advs, value=aval, by=usubjid paramcd, new=base)

DATA advs;
  SET advs;
  IF avisitn > 0 AND NMISS(aval, base) = 0 THEN chg = aval - base;
RUN;

/* The record of each visit for the analysis: the last one with a value */
%flag_first(
    data  = advs
  , where = (NOT MISSING(avisitn) AND NOT MISSING(aval))
  , by    = usubjid paramcd avisitn
  , order = adt vsseq
  , which = last
  , new   = anl01fl
)

/* The highest value after baseline of each subject and parameter */
%flag_first(
    data  = advs
  , where = (avisitn > 0 AND NOT MISSING(aval))
  , by    = usubjid paramcd
  , order = DESCENDING aval adt
  , new   = amaxfl
)

DATA adam.advs (LABEL='Vital Signs Analysis Dataset');
  SET advs;
RUN;

PROC PRINT DATA=adam.advs NOOBS;
  WHERE usubjid = '01-701-1015' AND paramcd = 'SYSBP';
  VAR avisit adt ady aval ablfl base chg anl01fl amaxfl;
RUN;
