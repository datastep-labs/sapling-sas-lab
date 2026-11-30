/* PROGRAM   06_adsl.sas
   book      Sapling SAS macros, chapter 6: ADSL
   purpose   ADSL of the study CDISCPILOT01: one row per subject
   inputs    SDTM: DM, EX, DS
   outputs   adam.adsl
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

OPTIONS VALIDVARNAME=UPCASE;
LIBNAME sdtm "&spl_root./sdtm" ACCESS=READONLY;
LIBNAME adam "&spl_root./adam";

/* The subjects: one row per subject of DM */
DATA adsl;
  SET sdtm.dm (KEEP=studyid usubjid subjid siteid age ageu sex race ethnic armcd arm actarmcd actarm);
RUN;

/* The treatments, their numbers (the order of the columns), the age group */
PROC FORMAT;
  INVALUE trtn
    'Placebo' = 0
    'Xanomeline Low Dose' = 54
    'Xanomeline High Dose' = 81
    OTHER = .;
RUN;

DATA adsl;
  SET adsl;
  LENGTH trt01p trt01a $40 agegr1 $5;
  trt01p  = arm;
  trt01pn = INPUT(arm, trtn.);
  trt01a  = actarm;
  trt01an = INPUT(actarm, trtn.);
       IF 18 <= age <= 64 THEN agegr1 = '18-64';
  ELSE IF age > 64        THEN agegr1 = '>64';
RUN;

/* The first and the last dose: the records of EX with a dose (placebo: dose 0) */
DATA ex_dose;
  SET sdtm.ex;
  WHERE exdose > 0 OR (exdose = 0 AND INDEX(extrt, 'PLACEBO') > 0);
  exstdt = INPUT(exstdtc, ?? YYMMDD10.);
  exendt = INPUT(exendtc, ?? YYMMDD10.);
  FORMAT exstdt exendt DATE9.;
RUN;

%pick(data=adsl, from=ex_dose, value=exstdt, order=exstdt exseq, format=DATE9., new=trtsdt)

DATA ex_end;
  SET ex_dose;
  WHERE NOT MISSING(exendt);
RUN;

%pick(data=adsl, from=ex_end, value=exendt, order=exendt exseq, which=last, format=DATE9., new=trtedt)

DATA adsl;
  SET adsl;
  IF NMISS(trtsdt, trtedt) = 0 THEN trtdurd = trtedt - trtsdt + 1;
RUN;

/* The populations: safety (a dose), randomized (a record RANDOMIZED in DS) */
%flag_if_any(
    data  = adsl
  , from  = sdtm.ex
  , where = (exdose > 0 OR (exdose = 0 AND INDEX(extrt, 'PLACEBO') > 0))
  , new   = saffl
)
%flag_if_any(data=adsl, from=sdtm.ds, where=(dsdecod = 'RANDOMIZED'), new=randfl)

/* The end of the study: the disposition event of each subject in DS */
DATA ds_end;
  SET sdtm.ds;
  WHERE dscat = 'DISPOSITION EVENT' AND dsdecod NE 'SCREEN FAILURE';
  dsstdt = INPUT(dsstdtc, ?? YYMMDD10.);
  FORMAT dsstdt DATE9.;
RUN;

%pick(data=adsl, from=ds_end, value=dsdecod, unique=yes, length=$40, new=dcdecod)
%pick(data=adsl, from=ds_end, value=dsstdt, unique=yes, format=DATE9., new=eosdt)

DATA adam.adsl (LABEL='Subject-Level Analysis Dataset');
  SET adsl;
  LENGTH eosstt $12 dcsreas $40;
       IF dcdecod = 'COMPLETED' THEN eosstt = 'COMPLETED';
  ELSE IF NOT MISSING(dcdecod)  THEN eosstt = 'DISCONTINUED';
  IF NOT MISSING(dcdecod) AND dcdecod NE 'COMPLETED' THEN dcsreas = dcdecod;
RUN;

PROC FREQ DATA=adam.adsl;
  TABLES trt01a * saffl * eosstt / LIST MISSING;
RUN;
