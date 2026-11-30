/* PROGRAM   08_adae.sas
   book      Sapling SAS macros, chapter 8: ADAE
   purpose   ADAE of the study CDISCPILOT01: one row per adverse event
   inputs    SDTM: AE; ADaM: ADSL (06_adsl.sas)
   outputs   adam.adae
   data      the public CDISC pilot study (pharmaversesdtm): no result of a study */
%LET spl_root = ..;   * the study folder: the lab, one folder above this program;

OPTIONS VALIDVARNAME=UPCASE;
LIBNAME sdtm "&spl_root./sdtm" ACCESS=READONLY;
LIBNAME adam "&spl_root./adam";

/* The records and the variables of the subject */
DATA adae;
  SET sdtm.ae (KEEP=studyid usubjid aeseq aeterm aedecod aebodsys aesev aeser aerel aestdtc aeendtc);
RUN;

%merge_subject(data=adae, from=adam.adsl, vars=trtsdt trtedt trt01a trt01an saffl)

/* The start date: a partial date gets the first day of its month (or year),
   but not a day before the first dose when the dose is in that month (or year) */
DATA adae;
  SET adae;
  LENGTH astdtf $1;
  IF LENGTH(aestdtc) >= 10 THEN astdt = INPUT(aestdtc, ?? YYMMDD10.);
  ELSE IF LENGTH(aestdtc) = 7 THEN DO;
    astdt  = INPUT(CATS(aestdtc, '-01'), ?? YYMMDD10.);
    astdtf = 'D';
    IF NOT MISSING(trtsdt) THEN DO;
      IF PUT(astdt, YYMMN6.) = PUT(trtsdt, YYMMN6.) AND astdt < trtsdt THEN astdt = trtsdt;
    END;
  END;
  ELSE IF LENGTH(aestdtc) = 4 THEN DO;
    astdt  = MDY(1, 1, INPUT(aestdtc, ?? 4.));
    astdtf = 'M';
    IF NOT MISSING(trtsdt) THEN DO;
      IF YEAR(astdt) = YEAR(trtsdt) AND astdt < trtsdt THEN astdt = trtsdt;
    END;
  END;
  FORMAT astdt DATE9.;
RUN;

/* The end date, the study day and the severity as a number */
DATA adae;
  SET adae;
  aendt = INPUT(aeendtc, ?? YYMMDD10.);
       IF NMISS(astdt, trtsdt) > 0 THEN astdy = .;
  ELSE IF astdt >= trtsdt          THEN astdy = astdt - trtsdt + 1;
  ELSE                                  astdy = astdt - trtsdt;
  asevn = WHICHC(aesev, 'MILD', 'MODERATE', 'SEVERE');
  FORMAT aendt DATE9.;
RUN;

/* Treatment-emergent: from the first dose to 30 days after the last dose */
DATA adae;
  SET adae;
  LENGTH trtemfl $1;
  IF NMISS(astdt, trtsdt, trtedt) = 0 THEN DO;
    IF trtsdt <= astdt <= trtedt + 30 THEN trtemfl = 'Y';
  END;
RUN;

/* The first occurrence of each preferred term of a subject */
%flag_first(data=adae, where=(trtemfl = 'Y'), by=usubjid aedecod, order=astdt aeseq, new=aoccpfl)

/* The first event at the worst severity of a subject */
%flag_first(
    data  = adae
  , where = (trtemfl = 'Y')
  , by    = usubjid
  , order = DESCENDING asevn astdt aeseq
  , new   = aoccifl
)

DATA adam.adae (LABEL='Adverse Events Analysis Dataset');
  SET adae;
RUN;

/* The subjects at their worst severity, in each arm of the safety population */
%worst(data=adam.adae, where=(trtemfl = 'Y'), var=aesev, levels='MILD' 'MODERATE' 'SEVERE', out=ae_worst)
%freq(
    data   = ae_worst
  , denom  = adam.adsl(WHERE=(saffl = 'Y'))
  , var    = aesev
  , by     = trt01a
  , levels = aesev 'MILD' 'MODERATE' 'SEVERE'
  , out    = worst_sev
)

PROC PRINT DATA=worst_sev NOOBS;
  WHERE stat = 'n';
  VAR trt01a aesev value text;
RUN;
