/* PROGRAM   _start.sas
   book      Sapling SAS macros: the start of every program of this folder (%INCLUDE "_start.sas")
   purpose   the libraries ADAM and SDTM, the example data in WORK (adsl: the safety population,
             adae, advs, adlb, adtte, adrs), the formats VISIT. and $SEXF.; the first run reads
             the transport files of data/ into adam/ and sdtm/ (a few seconds)
   data      the example data of the macros: the CDISC pilot study (pharmaverseadam,
             pharmaversesdtm, Apache License 2.0, data/NOTICE): no result of a study */
OPTIONS DLCREATEDIR;
LIBNAME adam "&spl_root./adam";
%IF NOT %SYSFUNC(EXIST(adam.adrs)) %THEN %DO;
  %import_xpt(dir=&spl_root./data, members=adsl adae advs adlb adtte adrs, out=&spl_root./adam)
  %import_xpt(dir=&spl_root./data, members=ds ex, out=&spl_root./sdtm)
%END;
OPTIONS NODLCREATEDIR;
%study(CDISCPILOT01, program=examples)
LIBNAME sdtm "&spl_root./sdtm" ACCESS=READONLY;

/* ADSL holds every subject: the examples use the safety population */
DATA adsl;
  SET adam.adsl;
  WHERE saffl = 'Y';
RUN;

/* the other data sets hold the subjects of the safety population only */
DATA adae;
  SET adam.adae;
RUN;
DATA advs;
  SET adam.advs;
RUN;
/* PARAMCD of ADLB is $3 (ALT, AST): $8 holds the codes that %relchange adds (_ALT) */
DATA adlb;
  LENGTH paramcd $8;
  SET adam.adlb;
RUN;
DATA adtte;
  SET adam.adtte;
RUN;
DATA adrs;
  SET adam.adrs;
RUN;

/* the visits of ADVS (AVISITN, in weeks) and the decode of SEX */
PROC FORMAT;
  VALUE visit
    0 = 'Baseline'
    2 = 'Week 2'
    4 = 'Week 4'
    6 = 'Week 6'
    8 = 'Week 8'
    12 = 'Week 12'
    16 = 'Week 16'
    20 = 'Week 20'
    24 = 'Week 24'
    26 = 'Week 26'
    99 = 'End of Treatment';
  VALUE $sexf
    'F' = 'Female'
    'M' = 'Male';
RUN;
