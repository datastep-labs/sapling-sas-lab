/* Sapling lab | Shared assertions for one example in a fresh session.
   Open a named example, e.g. describe.sas. It includes this file.
   The checks write one row per expectation to WORK.QC_RESULTS. */
%MACRO qc_open(name);
  %LOCAL h rc used;
  %LET used = 1;
  %LET h = %SYSFUNC(OPEN(sashelp.vmember(WHERE=(libname='WORK' AND memtype IN ('DATA','VIEW')))));
  %IF &h. %THEN %DO;
    %IF %SYSFUNC(FETCH(&h.)) NE 0 %THEN %LET used = 0;
    %LET rc = %SYSFUNC(CLOSE(&h.));
  %END;
  %IF &used. OR %SYSFUNC(LIBREF(USER)) = 0 OR &syscc. NE 0 %THEN %DO;
    %PUT ERROR: Start a fresh SAS session with an empty WORK and no USER library for this exercise.;
    %ABORT CANCEL;
  %END;
  %IF %LENGTH(%SYSFUNC(GETOPTION(USER))) %THEN %DO;
    %IF %UPCASE(%SYSFUNC(GETOPTION(USER))) NE WORK %THEN %ABORT CANCEL;
  %END;
  %GLOBAL qc_out qc_family qc_case spl_out;
  %LET qc_case = &name.;
  %LET qc_family = lab;
  %LET qc_out = %SYSFUNC(PATHNAME(WORK))/qc_&name.;
  DATA _NULL_;
    LENGTH root folder $1024;
    root = DCREATE("qc_&name.", PATHNAME('WORK'));
    IF NOT MISSING(root) THEN folder = DCREATE('files', root);
    IF MISSING(folder) THEN ABORT CANCEL;
  RUN;
  %LET spl_out = &qc_out./files;
  DATA qc_results;
    LENGTH engine $3 family $32 case $40;
    %_qc_len()
    CALL MISSING(engine, family, case, check, status, got, expected);
    STOP;
  RUN;
%MEND qc_open;

%MACRO qc_report(name, n);
  %LOCAL count passed;
  %LET count = 0;
  %LET passed = 0;
  DATA _NULL_;
    SET qc_results END=done;
    IF status = 'PASS' AND case = "&name." THEN correct + 1;
    IF done THEN DO;
      CALL SYMPUTX('count', _N_, 'L');
      CALL SYMPUTX('passed', correct, 'L');
    END;
  RUN;
  PROC REPORT DATA=qc_results NOWD;
    COLUMN check expected got status;
    DEFINE check    / DISPLAY 'Check' WIDTH=49 FLOW;
    DEFINE expected / DISPLAY 'Expected' WIDTH=24 FLOW;
    DEFINE got      / DISPLAY 'Observed' WIDTH=24 FLOW;
    DEFINE status   / DISPLAY 'Result' WIDTH=6;
  RUN;
  %IF &syscc. = 0 AND &count. = &n. AND &passed. = &n. %THEN %DO;
    %PUT NOTE: LAB PASS &name. &n. checks;
  %END;
  %ELSE %PUT ERROR: LAB FAIL &name. Review WORK.QC_RESULTS and the SAS log.;
%MEND qc_report;

%MACRO _qc_len() / DES = 'The columns of a check';
  LENGTH check $1024 status $4 got expected $200;
%MEND _qc_len;

%MACRO _qc_quiet() / DES = 'Notes off while the harness checks';
  %GLOBAL _qc_notes;
  %LET _qc_notes = %SYSFUNC(GETOPTION(NOTES));
  OPTIONS NONOTES;
%MEND _qc_quiet;

%MACRO _qc_loud() / DES = 'Notes back as they were';
  OPTIONS &_qc_notes.;
%MEND _qc_loud;

%MACRO _qc_append() / DES = 'Add the checks of _qc_new to qc_results';
  DATA _qc_new;
    LENGTH engine $3 family $32 case $40;
    SET _qc_new;
    engine = 'SAS';
    family = SYMGET('qc_family');
    case   = SYMGET('qc_case');
    IF status NE 'PASS' THEN PUT 'NOTE: [lab] FAIL ' case +(-1) ': ' check +(-1) ': found ' got
      +(-1) ', expected ' expected;
  RUN;
  PROC APPEND BASE=qc_results DATA=_qc_new FORCE;
  RUN;
  PROC DATASETS LIBRARY=work NOLIST NOWARN;
    DELETE _qc_new _qc_sel;
  QUIT;
%MEND _qc_append;

%MACRO _qc_nobs(ds) / DES = 'The number of rows of a data set';
  %LOCAL dsid n rc;
  %LET n = -1;
  %IF %SYSFUNC(EXIST(&ds.)) or %SYSFUNC(EXIST(&ds., VIEW)) %THEN %DO;
    %LET dsid = %SYSFUNC(OPEN(&ds.));
    %IF &dsid. %THEN %DO;
      %LET n  = %SYSFUNC(ATTRN(&dsid., NLOBSF));
      %LET rc = %SYSFUNC(CLOSE(&dsid.));
    %END;
  %END;
  &n.
%MEND _qc_nobs;

%MACRO qc_num(
     data   =         /* The result to check */
   , where  =         /* The one row: a condition */
   , var    = value   /* The variable */
   , expect =         /* The number expected: a number or a DATA step expression; . is missing */
   , tol    = 1E-9    /* The tolerance: relative, absolute below 1 */
   , what   =         /* What is checked, in words (default: the condition) */
) / DES = 'Check one number of a result';
  %_qc_quiet()
  %LOCAL n;
  %LET n = %_qc_nobs(&data.);
  %IF &n. > 0 %THEN %DO;
    DATA _qc_sel;
      SET &data.;
      %IF %LENGTH(%SUPERQ(where)) %THEN %DO;
        WHERE &where.;
      %END;
    RUN;
    %LET n = %_qc_nobs(_qc_sel);
  %END;
  DATA _qc_new;
    %_qc_len()
    check = CATX(' ', SYMGET('data'), '|', COALESCEC(SYMGET('what'), SYMGET('where')), '|',
      SYMGET('var'));
    expected = SYMGET('expect');
    %IF &n. = 1 %THEN %DO;
      SET _qc_sel;
      _got     = &var.;
      _exp     = &expect.;
      got      = STRIP(PUT(_got, BEST16.));
      expected = STRIP(PUT(_exp, BEST16.));
           IF MISSING(_exp) THEN status = IFC(MISSING(_got), 'PASS', 'FAIL');
      ELSE IF MISSING(_got) THEN status = 'FAIL';
      ELSE                       status = IFC(ABS(_got - _exp) <= &tol. * MAX(1, ABS(_exp)), 'PASS', 'FAIL');
    %END;
    %ELSE %DO;
      got    = CATX(' ', SYMGET('n'), 'rows (not one)');
      status = 'FAIL';
    %END;
    KEEP check status got expected;
  RUN;
  %_qc_append()
  %_qc_loud()
%MEND qc_num;

%MACRO qc_text(
     data   =         /* The result to check */
   , where  =         /* The one row: a condition */
   , var    = text    /* The variable */
   , expect =         /* The text expected, in quotes */
   , what   =         /* What is checked, in words (default: the condition) */
) / DES = 'Check one text of a result';
  %_qc_quiet()
  %LOCAL n;
  %LET n = %_qc_nobs(&data.);
  %IF &n. > 0 %THEN %DO;
    DATA _qc_sel;
      SET &data.;
      %IF %LENGTH(%SUPERQ(where)) %THEN %DO;
        WHERE &where.;
      %END;
    RUN;
    %LET n = %_qc_nobs(_qc_sel);
  %END;
  DATA _qc_new;
    %_qc_len()
    check = CATX(' ', SYMGET('data'), '|', COALESCEC(SYMGET('what'), SYMGET('where')), '|',
      SYMGET('var'));
    expected = &expect.;
    %IF &n. = 1 %THEN %DO;
      SET _qc_sel;
      got    = &var.;
      status = IFC(STRIP(got) = STRIP(expected), 'PASS', 'FAIL');
    %END;
    %ELSE %DO;
      got    = CATX(' ', SYMGET('n'), 'rows (not one)');
      status = 'FAIL';
    %END;
    KEEP check status got expected;
  RUN;
  %_qc_append()
  %_qc_loud()
%MEND qc_text;

%MACRO qc_nobs(
     data   =     /* The data set */
   , where  =     /* The rows to count: a condition */
   , expect =     /* The number of rows expected */
   , what   =     /* What is checked, in words */
) / DES = 'Check the number of rows of a data set';
  %_qc_quiet()
  %LOCAL n;
  %LET n = %_qc_nobs(&data.);
  %IF &n. > 0 and %LENGTH(%SUPERQ(where)) %THEN %DO;
    DATA _qc_sel;
      SET &data.;
      WHERE &where.;
    RUN;
    %LET n = %_qc_nobs(_qc_sel);
  %END;
  DATA _qc_new;
    %_qc_len()
    check    = CATX(' ', SYMGET('data'), '| rows', SYMGET('where'), '|', SYMGET('what'));
    expected = SYMGET('expect');
    IF SYMGET('n') = '-1' THEN got = 'no data set';
    ELSE                       got = SYMGET('n');
    status = IFC(got = expected, 'PASS', 'FAIL');
    KEEP check status got expected;
  RUN;
  %_qc_append()
  %_qc_loud()
%MEND qc_nobs;

%MACRO qc_exist(
     data   =     /* The data set */
   , expect = 1   /* 1: it exists, 0: it does not */
   , what   =     /* What is checked, in words */
) / DES = 'Check that a data set exists or not';
  %_qc_quiet()
  %LOCAL e;
  %LET e = %SYSFUNC(EXIST(&data.));
  DATA _qc_new;
    %_qc_len()
    check    = CATX(' ', SYMGET('data'), '| exists |', SYMGET('what'));
    got      = SYMGET('e');
    expected = SYMGET('expect');
    status   = IFC(got = expected, 'PASS', 'FAIL');
    KEEP check status got expected;
  RUN;
  %_qc_append()
  %_qc_loud()
%MEND qc_exist;

%MACRO qc_value(
     got    =     /* The text found (a macro variable resolved) */
   , expect =     /* The text expected */
   , what   =     /* What is checked, in words */
) / DES = 'Check a text against the text expected';
  %_qc_quiet()
  DATA _qc_new;
    %_qc_len()
    check    = SYMGET('what');
    got      = SYMGET('got');
    expected = SYMGET('expect');
    status   = IFC(STRIP(got) = STRIP(expected), 'PASS', 'FAIL');
    KEEP check status got expected;
  RUN;
  %_qc_append()
  %_qc_loud()
%MEND qc_value;

%MACRO qc_compare(
     base    =        /* The data set expected */
   , compare =        /* The data set found */
   , var     =        /* The variables to compare (default: all of base) */
   , tol     = 1E-9   /* The absolute tolerance of a number */
   , what    =        /* What is checked, in words */
) / DES = 'Check a data set against the data set expected';
  %_qc_quiet()
  %LOCAL rc nb nc;
  %LET nb = %_qc_nobs(&base.);
  %LET nc = %_qc_nobs(&compare.);
  %LET rc = -1;
  %IF &nc. >= 0 %THEN %DO;
    PROC COMPARE BASE=&base. COMPARE=&compare. NOPRINT METHOD=ABSOLUTE CRITERION=&tol.;
      %IF %LENGTH(&var.) %THEN %DO;
        VAR &var.;
      %END;
    RUN;
    %LET rc = &sysinfo.;
  %END;
  DATA _qc_new;
    %_qc_len()
    check    = CATX(' ', SYMGET('compare'), 'against', SYMGET('base'), '|', SYMGET('what'));
    expected = CATS(SYMGET('nb'), ' rows, the same values');
    rc       = INPUT(SYMGET('rc'), 8.);
         IF rc < 0                                             THEN got = 'no data set';
    ELSE IF BAND(rc, 8128) = 0 AND SYMGET('nb') = SYMGET('nc') THEN got = expected;
    ELSE                                                            got = CATS(SYMGET('nc'), ' rows, COMPARE code ', rc);
    status = IFC(got = expected, 'PASS', 'FAIL');
    KEEP check status got expected;
  RUN;
  %_qc_append()
  %_qc_loud()
%MEND qc_compare;

%MACRO qc_file(
     path   =     /* The file */
   , expect = 1   /* 1: it exists, 0: it does not */
   , what   =     /* What is checked, in words */
) / DES = 'Check that a file exists or not';
  %_qc_quiet()
  DATA _qc_new;
    %_qc_len()
    check    = CATX(' ', 'file:', SYMGET('path'), '|', SYMGET('what'));
    got      = CATS(FILEEXIST(SYMGET('path')));
    expected = SYMGET('expect');
    status   = IFC(got = expected, 'PASS', 'FAIL');
    KEEP check status got expected;
  RUN;
  %_qc_append()
  %_qc_loud()
%MEND qc_file;

%MACRO qc_filefind(
     path  =     /* The file, a text file */
   , find  =     /* The text a line holds */
   , count =     /* The number of lines expected */
   , min   =     /* Or: at least this number of lines */
   , what  =     /* What is checked, in words */
) / DES = 'Check the lines of a file that hold a text';
  %_qc_quiet()
  %IF not %SYSFUNC(FILEEXIST(&path.)) %THEN %DO;
    DATA _qc_new;
      %_qc_len()
      check    = CATX(' ', 'file:', SYMGET('path'), 'lines with', QUOTE(STRIP(SYMGET('find'))));
      got      = 'no file';
      expected = COALESCEC(SYMGET('count'), CATS('at least ', SYMGET('min')));
      status   = 'FAIL';
    RUN;
  %END;
  %ELSE %DO;
    DATA _qc_new;
      %_qc_len()
      RETAIN n 0;
      INFILE "&path." LRECL=32767 truncover END=eof;
      INPUT line $CHAR32767.;
      IF INDEX(line, STRIP(SYMGET('find'))) THEN n + 1;
      IF eof THEN DO;
        check = CATX(' ', 'file:', SYMGET('path'), 'lines with', QUOTE(STRIP(SYMGET('find'))), '|',
          SYMGET('what'));
        got = CATS(n);
        IF SYMGET('min') NE '' THEN DO;
          expected = CATS('at least ', SYMGET('min'));
          status   = IFC(n >= INPUT(SYMGET('min'), 8.), 'PASS', 'FAIL');
        END;
        ELSE DO;
          expected = SYMGET('count');
          status   = IFC(n = INPUT(expected, 8.), 'PASS', 'FAIL');
        END;
        OUTPUT;
      END;
      KEEP check status got expected;
    RUN;
  %END;
  %_qc_append()
  %_qc_loud()
%MEND qc_filefind;
