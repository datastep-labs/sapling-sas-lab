/* Independent pilot calculation for the public single-period example only.
   Set QC_DAYS to the approved pilot window for THIS check. Do not copy
   TRTEMFL, TRTSDT, TRTEDT or the imputed date flag from the analysis data.
   Run after the generated program. This check covers the example AE flag,
   not medical review, worsening, treatment attribution or every ADaM variable. */
%MACRO pilot_qc();
  %LOCAL differences unknown emergent nonemergent counted late subjects late_subjects ref_subjects;
  %IF NOT %SYMEXIST(qc_days) %THEN %DO;
    %PUT ERROR: [pilot] Set qc_days to 30, 14 or 7 for this exercise.;
    %RETURN;
  %END;
  %IF &qc_days. NE 30 AND &qc_days. NE 14 AND &qc_days. NE 7 %THEN %DO;
    %PUT ERROR: [pilot] This demonstration supports only 30, 14 and 7 days.;
    %RETURN;
  %END;
  %IF &syscc. > 4 OR NOT %SYSFUNC(EXIST(work.adae))
      OR NOT %SYSFUNC(EXIST(work.ad_summary)) %THEN %DO;
    %PUT ERROR: [pilot] Run the complete derivation in a fresh session first.;
    %RETURN;
  %END;
  /* Independent direct query of EX. The pilot has complete exposure starts. */
  PROC SQL;
    CREATE TABLE work.ref_dates AS
      SELECT studyid, usubjid,
             MIN(INPUT(SUBSTR(exstdtc,1,10), YYMMDD10.)) AS first_date,
             MAX(INPUT(SUBSTR(COALESCEC(exendtc,exstdtc),1,10), YYMMDD10.)) AS last_date
      FROM sdtm.ex
      WHERE exdose > 0 OR (exdose = 0 AND extrt = 'PLACEBO')
      GROUP BY studyid, usubjid;
    CREATE TABLE work.event_source AS
      SELECT a.studyid, a.usubjid, a.aeseq, a.aestdtc, b.first_date, b.last_date
      FROM sdtm.ae AS a LEFT JOIN work.ref_dates AS b
        ON a.studyid = b.studyid AND a.usubjid = b.usubjid;
  QUIT;
  %IF &syscc. > 4 %THEN %RETURN;
  DATA work.ref_events;
    LENGTH trtemfl teunkfl $1;
    SET work.event_source;
    onset = INPUT(SUBSTR(aestdtc,1,10), ?? YYMMDD10.);
    IF NMISS(onset, first_date, last_date) THEN teunkfl = 'Y';
    ELSE IF onset < first_date OR onset - last_date > &qc_days. THEN trtemfl = 'N';
    ELSE trtemfl = 'Y';
  RUN;
  %adam_compare(
       data = work.adae
     , from = work.ref_events
     , by   = studyid usubjid aeseq
     , vars = trtemfl teunkfl
     , out  = work.event_review
  )
  %IF &syscc. > 4 OR NOT %SYSFUNC(EXIST(work.event_review)) %THEN %RETURN;
  PROC SQL NOPRINT;
    SELECT COUNT(*), SUM(qcstatus NE 'PASS') INTO :counted TRIMMED, :differences TRIMMED
      FROM work.event_review;
    SELECT SUM(trtemfl='Y'), SUM(trtemfl='N'), SUM(teunkfl='Y')
      INTO :emergent TRIMMED, :nonemergent TRIMMED, :unknown TRIMMED
      FROM work.adae;
    SELECT COUNT(*) INTO :late TRIMMED
      FROM work.ref_events
      WHERE NMISS(onset, first_date, last_date)=0 AND onset >= first_date
        AND onset - last_date > 7 AND onset - last_date <= 30;
    /* Count subjects separately. The public pilot is a single study. */
    SELECT COUNT(DISTINCT usubjid) INTO :subjects TRIMMED
      FROM work.adae WHERE trtemfl='Y';
    SELECT COUNT(DISTINCT usubjid) INTO :ref_subjects TRIMMED
      FROM work.ref_events WHERE trtemfl='Y';
    SELECT COUNT(DISTINCT usubjid) INTO :late_subjects TRIMMED
      FROM work.ref_events
      WHERE NMISS(onset, first_date, last_date)=0 AND onset >= first_date
        AND onset - last_date > 7 AND onset - last_date <= 30;
  QUIT;
  %IF &syscc. > 4 %THEN %RETURN;
  %PUT PILOT EVENT QC | days=&qc_days. | compared=&counted. | differences=&differences.;
  %PUT PILOT FLAGS | Y=&emergent. | N=&nonemergent. | unknown=&unknown.;
  %PUT PILOT SENSITIVITY | onset 8 to 30 days after last dose=&late.;
  %PUT PILOT SUBJECTS | any Y=&subjects. | reference=&ref_subjects. | with late onset=&late_subjects.;
  %IF &counted. NE 1191 OR &differences. NE 0 OR &subjects. NE &ref_subjects. %THEN %DO;
    %PUT ERROR: [pilot] Investigate WORK.EVENT_REVIEW. Do not accept the result.;
    %RETURN;
  %END;
  %PUT NOTE: [pilot] All 1191 event keys and both flags agree with the separate query.;
%MEND pilot_qc;
%pilot_qc()
