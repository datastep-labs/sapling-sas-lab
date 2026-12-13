/* DRAFT FOR REVIEW | Sapling SAS 1.11.0 | Single treatment period
   Assign the source library read-only. Load Sapling. Use a new, empty WORK.
   Review AD_RULES, AD_SUMMARY and AD_QC. Independently reproduce study values.
   Rule SHA-256 d25af271c2dd53bbe2c22ae9a0c0719e04f0e151c397404c7f4ff292e930c3bc
   Inventory SHA-256 9da3270ff2a692dadd9e5842c16470920e0652a43afd3e97ab37b1338691f1e4
   Plan SHA-256 No source text attached
*/

%MACRO sp_make_adam();
  %LOCAL h rc invalid;
  %LET invalid = 0;
  %LET h = %SYSFUNC(OPEN(sashelp.vmember(WHERE=(libname='WORK' AND memtype IN ('DATA','VIEW')))));
  %IF NOT &h. %THEN %LET invalid = 1;
  %ELSE %DO;
    %IF %SYSFUNC(FETCH(&h.)) = 0 %THEN %LET invalid = 1;
    %LET rc = %SYSFUNC(CLOSE(&h.));
  %END;
  %IF %LENGTH(%SYSFUNC(GETOPTION(USER))) %THEN %DO;
    %IF %UPCASE(%SYSFUNC(GETOPTION(USER))) NE WORK %THEN %LET invalid = 1;
  %END;
  %IF &invalid. OR %SYSFUNC(LIBREF(USER)) = 0 OR &syscc. > 4 %THEN %DO;
    %PUT ERROR: [draft] Use a fresh session with empty WORK and no USER library.;
    %RETURN;
  %END;
  /* Confirm all records belong to the requested study before derivation. */
  %IF NOT %SYSFUNC(EXIST(SDTM.DM)) %THEN %DO;
    %PUT ERROR: [draft] Missing input SDTM.DM.;
    %RETURN;
  %END;
  DATA _NULL_;
    SET SDTM.DM(KEEP=studyid);
    IF studyid NE 'CDISCPILOT01' THEN CALL SYMPUTX('invalid', 1, 'L');
  RUN;
  %IF &invalid. OR &syserr. > 4 %THEN %DO;
    %PUT ERROR: [draft] Check STUDYID in SDTM.DM.;
    %RETURN;
  %END;
  %IF NOT %SYSFUNC(EXIST(SDTM.EX)) %THEN %DO;
    %PUT ERROR: [draft] Missing input SDTM.EX.;
    %RETURN;
  %END;
  DATA _NULL_;
    SET SDTM.EX(KEEP=studyid);
    IF studyid NE 'CDISCPILOT01' THEN CALL SYMPUTX('invalid', 1, 'L');
  RUN;
  %IF &invalid. OR &syserr. > 4 %THEN %DO;
    %PUT ERROR: [draft] Check STUDYID in SDTM.EX.;
    %RETURN;
  %END;
  %IF NOT %SYSFUNC(EXIST(SDTM.AE)) %THEN %DO;
    %PUT ERROR: [draft] Missing input SDTM.AE.;
    %RETURN;
  %END;
  DATA _NULL_;
    SET SDTM.AE(KEEP=studyid);
    IF studyid NE 'CDISCPILOT01' THEN CALL SYMPUTX('invalid', 1, 'L');
  RUN;
  %IF &invalid. OR &syserr. > 4 %THEN %DO;
    %PUT ERROR: [draft] Check STUDYID in SDTM.AE.;
    %RETURN;
  %END;
  %IF NOT %SYSFUNC(EXIST(SDTM.VS)) %THEN %DO;
    %PUT ERROR: [draft] Missing input SDTM.VS.;
    %RETURN;
  %END;
  DATA _NULL_;
    SET SDTM.VS(KEEP=studyid);
    IF studyid NE 'CDISCPILOT01' THEN CALL SYMPUTX('invalid', 1, 'L');
  RUN;
  %IF &invalid. OR &syserr. > 4 %THEN %DO;
    %PUT ERROR: [draft] Check STUDYID in SDTM.VS.;
    %RETURN;
  %END;
  %IF NOT %SYSFUNC(EXIST(SDTM.LB)) %THEN %DO;
    %PUT ERROR: [draft] Missing input SDTM.LB.;
    %RETURN;
  %END;
  DATA _NULL_;
    SET SDTM.LB(KEEP=studyid);
    IF studyid NE 'CDISCPILOT01' THEN CALL SYMPUTX('invalid', 1, 'L');
  RUN;
  %IF &invalid. OR &syserr. > 4 %THEN %DO;
    %PUT ERROR: [draft] Check STUDYID in SDTM.LB.;
    %RETURN;
  %END;

  /* Inspect only the selected source columns and attach named qualifiers. */
  %sdtm_inventory(lib=SDTM, domains=DM EX AE VS LB, out=work.ad_catalog)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.ad_catalog)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.AD_CATALOG. Stop and review the log.;
    %RETURN;
  %END;

  /* Preserve all DM rows, including subjects with no qualifying exposure. */
  %adam_adsl(data=SDTM.DM, from=SDTM.EX,
             where=(exdose > 0 OR (exdose = 0 AND extrt IN ('PLACEBO'))),
             planned=ARM, actual=ACTARM,
             endrule=start, safety=exposed, out=work.adsl)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.adsl)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.ADSL. Stop and review the log.;
    %RETURN;
  %END;
  %adam_check(data=work.adsl, kind=ADSL, out=work.qc_adsl)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.qc_adsl)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.QC_ADSL. Stop and review the log.;
    %RETURN;
  %END;

  /* Preserve original AE text and sequence. Leave partial analysis dates missing. */
  %adam_ae(data=SDTM.AE, from=work.adsl, days=14, out=work.adae)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.adae)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.ADAE. Stop and review the log.;
    %RETURN;
  %END;
  %adam_check(data=work.adae, kind=ADAE, out=work.qc_adae)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.qc_adae)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.QC_ADAE. Stop and review the log.;
    %RETURN;
  %END;

  /* ADVS | Test, standardized unit and optional measurement qualifier. */
  DATA work.map_vs;
    LENGTH testcd paramcd $8 unit qualval param $200;
    testcd = 'SYSBP';
    unit = 'mmHg';
    qualval = 'SUPINE';
    paramcd = 'SBPSUP';
    param = 'Supine Systolic Blood Pressure (mmHg)';
    OUTPUT;
    testcd = 'DIABP';
    unit = 'mmHg';
    qualval = 'SUPINE';
    paramcd = 'DBPSUP';
    param = 'Supine Diastolic Blood Pressure (mmHg)';
    OUTPUT;
    testcd = 'SYSBP';
    unit = 'mmHg';
    qualval = 'STANDING';
    paramcd = 'SBPSTD';
    param = 'Standing Systolic Blood Pressure (mmHg)';
    OUTPUT;
    testcd = 'DIABP';
    unit = 'mmHg';
    qualval = 'STANDING';
    paramcd = 'DBPSTD';
    param = 'Standing Diastolic Blood Pressure (mmHg)';
    OUTPUT;
  RUN;
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.map_vs)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.MAP_VS. Stop and review the log.;
    %RETURN;
  %END;
  %adam_bds(data=SDTM.VS, from=work.adsl, domain=VS, map=work.map_vs,
            where=(NOT MISSING(VSSTRESN)),
            qual=VSPOS, kind=numeric, out=work.rows_vs)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.rows_vs)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.ROWS_VS. Stop and review the log.;
    %RETURN;
  %END;
  %adam_change(data=work.rows_vs, where=(NOT MISSING(ady) AND ady < 0),
               post=(ady > 0), out=work.changes_vs)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.changes_vs)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.CHANGES_VS. Stop and review the log.;
    %RETURN;
  %END;
  DATA work.win_vs;
    LENGTH avisit $200;
    avisit = 'Week 1';
    avisitn = 1;
    awlo = 5; awtarget = 8; awhi = 11;
    OUTPUT;
    avisit = 'Week 2';
    avisitn = 2;
    awlo = 12; awtarget = 15; awhi = 18;
    OUTPUT;
    avisit = 'Week 3';
    avisitn = 3;
    awlo = 19; awtarget = 22; awhi = 25;
    OUTPUT;
    avisit = 'Week 4';
    avisitn = 4;
    awlo = 26; awtarget = 29; awhi = 32;
    OUTPUT;
    avisit = 'Week 5';
    avisitn = 5;
    awlo = 33; awtarget = 36; awhi = 39;
    OUTPUT;
    avisit = 'Week 6';
    avisitn = 6;
    awlo = 40; awtarget = 43; awhi = 46;
    OUTPUT;
    avisit = 'Week 7';
    avisitn = 7;
    awlo = 47; awtarget = 50; awhi = 53;
    OUTPUT;
    avisit = 'Week 8';
    avisitn = 8;
    awlo = 54; awtarget = 57; awhi = 60;
    OUTPUT;
    avisit = 'Week 9';
    avisitn = 9;
    awlo = 61; awtarget = 64; awhi = 67;
    OUTPUT;
    avisit = 'Week 10';
    avisitn = 10;
    awlo = 68; awtarget = 71; awhi = 74;
    OUTPUT;
    avisit = 'Week 11';
    avisitn = 11;
    awlo = 75; awtarget = 78; awhi = 81;
    OUTPUT;
    avisit = 'Week 12';
    avisitn = 12;
    awlo = 82; awtarget = 85; awhi = 88;
    OUTPUT;
    avisit = 'Week 13';
    avisitn = 13;
    awlo = 89; awtarget = 92; awhi = 95;
    OUTPUT;
    avisit = 'Week 14';
    avisitn = 14;
    awlo = 96; awtarget = 99; awhi = 102;
    OUTPUT;
    avisit = 'Week 15';
    avisitn = 15;
    awlo = 103; awtarget = 106; awhi = 109;
    OUTPUT;
    avisit = 'Week 16';
    avisitn = 16;
    awlo = 110; awtarget = 113; awhi = 116;
    OUTPUT;
    avisit = 'Week 17';
    avisitn = 17;
    awlo = 117; awtarget = 120; awhi = 123;
    OUTPUT;
    avisit = 'Week 18';
    avisitn = 18;
    awlo = 124; awtarget = 127; awhi = 130;
    OUTPUT;
    avisit = 'Week 19';
    avisitn = 19;
    awlo = 131; awtarget = 134; awhi = 137;
    OUTPUT;
    avisit = 'Week 20';
    avisitn = 20;
    awlo = 138; awtarget = 141; awhi = 144;
    OUTPUT;
    avisit = 'Week 21';
    avisitn = 21;
    awlo = 145; awtarget = 148; awhi = 151;
    OUTPUT;
    avisit = 'Week 22';
    avisitn = 22;
    awlo = 152; awtarget = 155; awhi = 158;
    OUTPUT;
    avisit = 'Week 23';
    avisitn = 23;
    awlo = 159; awtarget = 162; awhi = 165;
    OUTPUT;
    avisit = 'Week 24';
    avisitn = 24;
    awlo = 166; awtarget = 169; awhi = 172;
    OUTPUT;
    avisit = 'Week 25';
    avisitn = 25;
    awlo = 173; awtarget = 176; awhi = 179;
    OUTPUT;
    avisit = 'Week 26';
    avisitn = 26;
    awlo = 180; awtarget = 183; awhi = 186;
    OUTPUT;
  RUN;
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.win_vs)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.WIN_VS. Stop and review the log.;
    %RETURN;
  %END;
  %adam_visit(data=work.changes_vs, from=work.win_vs, where=(NOT MISSING(aval)),
              tie=later, out=work.advs)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.advs)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.ADVS. Stop and review the log.;
    %RETURN;
  %END;
  %adam_check(data=work.advs, kind=BDS, changes=yes, visitqc=yes, out=work.qc_advs)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.qc_advs)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.QC_ADVS. Stop and review the log.;
    %RETURN;
  %END;

  /* ADLB | Test, standardized unit and optional measurement qualifier. */
  DATA work.map_lb;
    LENGTH testcd paramcd $8 unit qualval param $200;
    testcd = 'ALT';
    unit = 'U/L';
    qualval = '';
    paramcd = 'ALT';
    param = 'Alanine Aminotransferase (U/L)';
    OUTPUT;
    testcd = 'AST';
    unit = 'U/L';
    qualval = '';
    paramcd = 'AST';
    param = 'Aspartate Aminotransferase (U/L)';
    OUTPUT;
  RUN;
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.map_lb)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.MAP_LB. Stop and review the log.;
    %RETURN;
  %END;
  %adam_bds(data=SDTM.LB, from=work.adsl, domain=LB, map=work.map_lb,
            kind=numeric, out=work.rows_lb)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.rows_lb)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.ROWS_LB. Stop and review the log.;
    %RETURN;
  %END;
  %adam_change(data=work.rows_lb, where=(NOT MISSING(ady) AND ady < 0),
               post=(ady > 0), out=work.changes_lb)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.changes_lb)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.CHANGES_LB. Stop and review the log.;
    %RETURN;
  %END;
  DATA work.win_lb;
    LENGTH avisit $200;
    avisit = 'Week 1';
    avisitn = 1;
    awlo = 5; awtarget = 8; awhi = 11;
    OUTPUT;
    avisit = 'Week 2';
    avisitn = 2;
    awlo = 12; awtarget = 15; awhi = 18;
    OUTPUT;
    avisit = 'Week 3';
    avisitn = 3;
    awlo = 19; awtarget = 22; awhi = 25;
    OUTPUT;
    avisit = 'Week 4';
    avisitn = 4;
    awlo = 26; awtarget = 29; awhi = 32;
    OUTPUT;
    avisit = 'Week 5';
    avisitn = 5;
    awlo = 33; awtarget = 36; awhi = 39;
    OUTPUT;
    avisit = 'Week 6';
    avisitn = 6;
    awlo = 40; awtarget = 43; awhi = 46;
    OUTPUT;
    avisit = 'Week 7';
    avisitn = 7;
    awlo = 47; awtarget = 50; awhi = 53;
    OUTPUT;
    avisit = 'Week 8';
    avisitn = 8;
    awlo = 54; awtarget = 57; awhi = 60;
    OUTPUT;
    avisit = 'Week 9';
    avisitn = 9;
    awlo = 61; awtarget = 64; awhi = 67;
    OUTPUT;
    avisit = 'Week 10';
    avisitn = 10;
    awlo = 68; awtarget = 71; awhi = 74;
    OUTPUT;
    avisit = 'Week 11';
    avisitn = 11;
    awlo = 75; awtarget = 78; awhi = 81;
    OUTPUT;
    avisit = 'Week 12';
    avisitn = 12;
    awlo = 82; awtarget = 85; awhi = 88;
    OUTPUT;
    avisit = 'Week 13';
    avisitn = 13;
    awlo = 89; awtarget = 92; awhi = 95;
    OUTPUT;
    avisit = 'Week 14';
    avisitn = 14;
    awlo = 96; awtarget = 99; awhi = 102;
    OUTPUT;
    avisit = 'Week 15';
    avisitn = 15;
    awlo = 103; awtarget = 106; awhi = 109;
    OUTPUT;
    avisit = 'Week 16';
    avisitn = 16;
    awlo = 110; awtarget = 113; awhi = 116;
    OUTPUT;
    avisit = 'Week 17';
    avisitn = 17;
    awlo = 117; awtarget = 120; awhi = 123;
    OUTPUT;
    avisit = 'Week 18';
    avisitn = 18;
    awlo = 124; awtarget = 127; awhi = 130;
    OUTPUT;
    avisit = 'Week 19';
    avisitn = 19;
    awlo = 131; awtarget = 134; awhi = 137;
    OUTPUT;
    avisit = 'Week 20';
    avisitn = 20;
    awlo = 138; awtarget = 141; awhi = 144;
    OUTPUT;
    avisit = 'Week 21';
    avisitn = 21;
    awlo = 145; awtarget = 148; awhi = 151;
    OUTPUT;
    avisit = 'Week 22';
    avisitn = 22;
    awlo = 152; awtarget = 155; awhi = 158;
    OUTPUT;
    avisit = 'Week 23';
    avisitn = 23;
    awlo = 159; awtarget = 162; awhi = 165;
    OUTPUT;
    avisit = 'Week 24';
    avisitn = 24;
    awlo = 166; awtarget = 169; awhi = 172;
    OUTPUT;
    avisit = 'Week 25';
    avisitn = 25;
    awlo = 173; awtarget = 176; awhi = 179;
    OUTPUT;
    avisit = 'Week 26';
    avisitn = 26;
    awlo = 180; awtarget = 183; awhi = 186;
    OUTPUT;
  RUN;
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.win_lb)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.WIN_LB. Stop and review the log.;
    %RETURN;
  %END;
  %adam_visit(data=work.changes_lb, from=work.win_lb, where=(NOT MISSING(aval)),
              tie=later, out=work.adlb)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.adlb)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.ADLB. Stop and review the log.;
    %RETURN;
  %END;
  %adam_check(data=work.adlb, kind=BDS, changes=yes, visitqc=yes, out=work.qc_adlb)
  %IF &syserr. > 4 OR NOT %SYSFUNC(EXIST(work.qc_adlb)) %THEN %DO;
    %PUT ERROR: [draft] Missing or incomplete WORK.QC_ADLB. Stop and review the log.;
    %RETURN;
  %END;

  /* Review denominators, all exclusions and record-level issues. */
  DATA work.ad_counts;
    LENGTH dataset $8;
    IF 0 THEN SET SDTM.DM(KEEP=studyid) NOBS=_in_DM;
    IF 0 THEN SET work.ADSL(KEEP=studyid) NOBS=_out_DM;
    dataset = 'ADSL';
    source_rows = _in_DM; analysis_rows = _out_DM;
    excluded = source_rows - analysis_rows;
    IF excluded NE 0 THEN CALL SYMPUTX('invalid', 1, 'L');
    OUTPUT;
    IF 0 THEN SET SDTM.AE(KEEP=studyid) NOBS=_in_AE;
    IF 0 THEN SET work.ADAE(KEEP=studyid) NOBS=_out_AE;
    dataset = 'ADAE';
    source_rows = _in_AE; analysis_rows = _out_AE;
    excluded = source_rows - analysis_rows;
    IF excluded NE 0 THEN CALL SYMPUTX('invalid', 1, 'L');
    OUTPUT;
    IF 0 THEN SET SDTM.VS(KEEP=studyid) NOBS=_in_VS;
    IF 0 THEN SET work.ADVS(KEEP=studyid) NOBS=_out_VS;
    dataset = 'ADVS';
    source_rows = _in_VS; analysis_rows = _out_VS;
    excluded = source_rows - analysis_rows;
    IF excluded < 0 THEN CALL SYMPUTX('invalid', 1, 'L');
    OUTPUT;
    IF 0 THEN SET SDTM.LB(KEEP=studyid) NOBS=_in_LB;
    IF 0 THEN SET work.ADLB(KEEP=studyid) NOBS=_out_LB;
    dataset = 'ADLB';
    source_rows = _in_LB; analysis_rows = _out_LB;
    excluded = source_rows - analysis_rows;
    IF excluded NE 0 THEN CALL SYMPUTX('invalid', 1, 'L');
    OUTPUT;
    KEEP dataset source_rows analysis_rows excluded;
    STOP;
  RUN;
  DATA work.ad_rules;
    LENGTH dataset $8 variables $512 source $200 rule $4096 basis $200;
    LENGTH rules_sha256 inventory_sha256 plan_sha256 $64;
    rules_sha256 = 'd25af271c2dd53bbe2c22ae9a0c0719e04f0e151c397404c7f4ff292e930c3bc';
    inventory_sha256 = '9da3270ff2a692dadd9e5842c16470920e0652a43afd3e97ab37b1338691f1e4';
    plan_sha256 = '';
    dataset = 'ADSL';
    variables = 'TRT01P TRT01A';
    source = 'DM.ARM DM.ACTARM';
    rule = 'Copy planned and actual treatment independently.';
    basis = 'Pilot exercise only. Count positive doses and named placebo.';
    OUTPUT;
    dataset = 'ADSL';
    variables = 'TRTSDT TRTEDT FEXSEQ LEXSEQ';
    source = 'EX.EXSTDTC EX.EXENDTC EX.EXSEQ';
    rule = 'First start and last end among qualifying exposures. Missing end rule ' ||
      'start. Selection exdose > 0 OR (exdose = 0 AND extrt IN ' ||
      '2827504c414345424f272929'x;
    basis = 'Pilot exercise only. Count positive doses and named placebo.';
    OUTPUT;
    dataset = 'ADSL';
    variables = 'TRTEDTF';
    source = 'EX.EXENDTC EX.EXSTDTC EX.EXSEQ';
    rule = 'Y only when the selected final exposure end was entirely imputed from ' ||
      'its start. Leave observed ends blank.';
    basis = 'Pilot exercise only. Count positive doses and named placebo.';
    OUTPUT;
    dataset = 'ADSL';
    variables = 'SAFFL';
    source = 'EX';
    rule = 'Y if at least one qualifying exposure, N otherwise.';
    basis = 'Pilot exercise only. Count positive doses and named placebo.';
    OUTPUT;
    dataset = 'ADAE';
    variables = 'ASEQ TRTP TRTA TRTSDT TRTEDT';
    source = 'AE.AESEQ ADSL.TRT01P ADSL.TRT01A ADSL.TRTSDT ADSL.TRTEDT';
    rule = 'Sequence in AESEQ order within subject. Carry subject treatments and ' ||
      'exposure dates independently.';
    basis = 'Illustrative inclusive 14-day onset rule. No worsening assessment.';
    OUTPUT;
    dataset = 'ADAE';
    variables = 'ASTDT AENDT ASTDY AENDY';
    source = 'AE.AESTDTC AE.AEENDTC ADSL.TRTSDT';
    rule = 'Local complete dates. Relative day skips zero.';
    basis = 'Illustrative inclusive 14-day onset rule. No worsening assessment.';
    OUTPUT;
    dataset = 'ADAE';
    variables = 'TRTEMFL TEUNKFL';
    source = 'AE.AESTDTC ADSL.TRTSDT ADSL.TRTEDT';
    rule = 'Onset within first exposure through last exposure plus 14 days ' ||
      'inclusive. Flag indeterminate cases. No worsening assessment.';
    basis = 'Illustrative inclusive 14-day onset rule. No worsening assessment.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'SBPSUP';
    source = 'VS.VSSTRESN';
    rule = 'Supine Systolic Blood Pressure (mmHg) from SYSBP, unit mmHg, VSPOS = ' ||
      'SUPINE.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'DBPSUP';
    source = 'VS.VSSTRESN';
    rule = 'Supine Diastolic Blood Pressure (mmHg) from DIABP, unit mmHg, VSPOS = ' ||
      'SUPINE.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'SBPSTD';
    source = 'VS.VSSTRESN';
    rule = 'Standing Systolic Blood Pressure (mmHg) from SYSBP, unit mmHg, VSPOS = ' ||
      'STANDING.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'DBPSTD';
    source = 'VS.VSSTRESN';
    rule = 'Standing Diastolic Blood Pressure (mmHg) from DIABP, unit mmHg, VSPOS = ' ||
      'STANDING.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'ASEQ TRTP TRTA TRTSDT TRTEDT';
    source = 'VS.VSSEQ ADSL.TRT01P ADSL.TRT01A ADSL.TRTSDT ADSL.TRTEDT';
    rule = 'Sequence in source order by source sequence within subject after ' ||
      'selection. Carry subject treatments and exposure dates.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'PARAMCD PARAM AVAL ADT ADY SRCDOM SRCVAR SRCSEQ';
    source = 'VS.VSSTRESN VS.VSDTC VS.VSSEQ';
    rule = 'Observed rows. Scope all-records. Missing results exclude. Keep source ' ||
      'sequence and local calendar date. No implicit unit conversion.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'ABLFL BASE CHG PCHG';
    source = 'ADT ADY ASEQ AVAL';
    rule = 'Last nonmissing result before day 1. Exclude missing days. Highest ASEQ ' ||
      'breaks date ties. Change thereafter. Leave percent missing at zero ' ||
      'baseline.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 1 (1). Target 8 within days 5 to 11 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 2 (2). Target 15 within days 12 to 18 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 3 (3). Target 22 within days 19 to 25 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 4 (4). Target 29 within days 26 to 32 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 5 (5). Target 36 within days 33 to 39 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 6 (6). Target 43 within days 40 to 46 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 7 (7). Target 50 within days 47 to 53 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 8 (8). Target 57 within days 54 to 60 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 9 (9). Target 64 within days 61 to 67 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 10 (10). Target 71 within days 68 to 74 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 11 (11). Target 78 within days 75 to 81 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 12 (12). Target 85 within days 82 to 88 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 13 (13). Target 92 within days 89 to 95 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 14 (14). Target 99 within days 96 to 102 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 15 (15). Target 106 within days 103 to 109 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 16 (16). Target 113 within days 110 to 116 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 17 (17). Target 120 within days 117 to 123 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 18 (18). Target 127 within days 124 to 130 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 19 (19). Target 134 within days 131 to 137 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 20 (20). Target 141 within days 138 to 144 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 21 (21). Target 148 within days 145 to 151 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 22 (22). Target 155 within days 152 to 158 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 23 (23). Target 162 within days 159 to 165 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 24 (24). Target 169 within days 166 to 172 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 25 (25). Target 176 within days 173 to 179 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 26 (26). Target 183 within days 180 to 186 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADVS';
    variables = 'ANL01FL AWTDIFF AWRANGE AWU';
    source = 'ADY ASEQ AVAL';
    rule = 'Closest nonmissing result by subject, parameter and window. No day zero. ' ||
      'Prefer the later day, then smallest sequence. Retain all rows.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'ALT';
    source = 'LB.LBSTRESN';
    rule = 'Alanine Aminotransferase (U/L) from ALT, unit U/L.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AST';
    source = 'LB.LBSTRESN';
    rule = 'Aspartate Aminotransferase (U/L) from AST, unit U/L.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'ASEQ TRTP TRTA TRTSDT TRTEDT';
    source = 'LB.LBSEQ ADSL.TRT01P ADSL.TRT01A ADSL.TRTSDT ADSL.TRTEDT';
    rule = 'Sequence in source order by source sequence within subject after ' ||
      'selection. Carry subject treatments and exposure dates.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'PARAMCD PARAM AVAL ADT ADY SRCDOM SRCVAR SRCSEQ';
    source = 'LB.LBSTRESN LB.LBDTC LB.LBSEQ';
    rule = 'Observed rows. Scope all-records. Missing results keep. Keep source ' ||
      'sequence and local calendar date. No implicit unit conversion.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'ABLFL BASE CHG PCHG';
    source = 'ADT ADY ASEQ AVAL';
    rule = 'Last nonmissing result before day 1. Exclude missing days. Highest ASEQ ' ||
      'breaks date ties. Change thereafter. Leave percent missing at zero ' ||
      'baseline.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 1 (1). Target 8 within days 5 to 11 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 2 (2). Target 15 within days 12 to 18 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 3 (3). Target 22 within days 19 to 25 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 4 (4). Target 29 within days 26 to 32 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 5 (5). Target 36 within days 33 to 39 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 6 (6). Target 43 within days 40 to 46 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 7 (7). Target 50 within days 47 to 53 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 8 (8). Target 57 within days 54 to 60 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 9 (9). Target 64 within days 61 to 67 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 10 (10). Target 71 within days 68 to 74 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 11 (11). Target 78 within days 75 to 81 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 12 (12). Target 85 within days 82 to 88 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 13 (13). Target 92 within days 89 to 95 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 14 (14). Target 99 within days 96 to 102 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 15 (15). Target 106 within days 103 to 109 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 16 (16). Target 113 within days 110 to 116 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 17 (17). Target 120 within days 117 to 123 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 18 (18). Target 127 within days 124 to 130 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 19 (19). Target 134 within days 131 to 137 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 20 (20). Target 141 within days 138 to 144 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 21 (21). Target 148 within days 145 to 151 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 22 (22). Target 155 within days 152 to 158 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 23 (23). Target 162 within days 159 to 165 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 24 (24). Target 169 within days 166 to 172 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 25 (25). Target 176 within days 173 to 179 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'AVISIT AVISITN AWTARGET AWLO AWHI';
    source = 'ADY';
    rule = 'Week 26 (26). Target 183 within days 180 to 186 inclusive.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
    dataset = 'ADLB';
    variables = 'ANL01FL AWTDIFF AWRANGE AWU';
    source = 'ADY ASEQ AVAL';
    rule = 'Closest nonmissing result by subject, parameter and window. No day zero. ' ||
      'Prefer the later day, then smallest sequence. Retain all rows.';
    basis = 'Teaching example only. Observed result, prior day baseline, weekly ' ||
      'windows.';
    OUTPUT;
  RUN;
  DATA work.ad_qc;
    LENGTH dataset $8;
    SET work.qc_ADSL(IN=_is_ADSL)
        work.qc_ADAE(IN=_is_ADAE)
        work.qc_ADVS(IN=_is_ADVS)
        work.qc_ADLB(IN=_is_ADLB);
    IF _is_ADSL THEN dataset = 'ADSL';
    IF _is_ADAE THEN dataset = 'ADAE';
    IF _is_ADVS THEN dataset = 'ADVS';
    IF _is_ADLB THEN dataset = 'ADLB';
    IF qcstatus NE 'PASS' THEN CALL SYMPUTX('invalid', 1, 'L');
  RUN;
  /* Aggregate review only. No subject identifiers or observations. */
  PROC SQL NOPRINT;
    CREATE TABLE work.ad_summary AS
    SELECT c.dataset, c.source_rows, c.analysis_rows, c.excluded,
           COUNT(q.qcstatus) AS checks,
           SUM(CASE WHEN q.qcstatus = 'PASS' THEN 0 ELSE 1 END) AS failures,
           'd25af271c2dd53bbe2c22ae9a0c0719e04f0e151c397404c7f4ff292e930c3bc' AS rules_sha256 LENGTH=64
    FROM work.ad_counts AS c LEFT JOIN work.ad_qc AS q ON c.dataset = q.dataset
    GROUP BY c.dataset, c.source_rows, c.analysis_rows, c.excluded
    ORDER BY c.dataset;
  QUIT;
  DATA _NULL_;
    SET work.ad_summary;
    IF checks NE analysis_rows OR failures OR checks < 1 THEN CALL SYMPUTX('invalid', 1, 'L');
  RUN;
  PROC PRINT DATA=work.ad_summary NOOBS;
    VAR dataset source_rows analysis_rows excluded checks failures;
  RUN;
  %IF &invalid. OR &syscc. > 4 %THEN %DO;
    %PUT ERROR: [draft] Review the log and WORK.AD_QC before using any output.;
  %END;
  %ELSE %PUT NOTE: [draft] Structural checks complete. Independent review required.;
%MEND sp_make_adam;
%sp_make_adam()
