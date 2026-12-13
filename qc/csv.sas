/* Sapling SAS lab | Check %csv | 1.11.0
   The records of a listing as CSV

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   The file <out>/listings/l_vt.csv: "USUBJID,AETERM,ASTDT,AESEQ";
   "S-001,HEADACHE,03JAN2025,1"; "S-001,\"Pain, chest\",09JAN2025,2"; "S-002,\"He said
   \"\"no\"\"\",11FEB2025,1"; "S-003,,01MAR2025," (a blank text and a missing number
   empty); 6 lines.
   Basis
   CSV of the data lines by hand (RFC 4180; DATE9.).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/csv.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/csv.sas
*/
%INCLUDE "_checks.sas";
%qc_open(csv)

/* Records of a listing: a repeated subject, a comma, quotes, a blank text and a missing number, a text of 69 characters, dates */
DATA qc_o_lis;
  LENGTH usubjid $8 aeterm $80;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ aeterm $ astdt :YYMMDD10. aeseq;
  FORMAT astdt DATE9.;
  LABEL aeterm = "Reported term" astdt = "Start date";
DATALINES4;
S-001|HEADACHE|2025-01-03|1
S-001|Pain, chest|2025-01-09|2
S-002|He said "no"|2025-02-11|1
S-003||2025-03-01|
S-004|General disorders and administration site conditions of a long kind|2025-04-02|3
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%LET qc_o_old = LS=%SYSFUNC(GETOPTION(LS)) PS=%SYSFUNC(GETOPTION(PS)) %SYSFUNC(GETOPTION(DATE)) %SYSFUNC(GETOPTION(NUMBER)) %SYSFUNC(GETOPTION(CENTER)) VALIDVARNAME=%SYSFUNC(GETOPTION(VALIDVARNAME)) %SYSFUNC(GETOPTION(FMTERR)) MISSING="%SYSFUNC(GETOPTION(MISSING))";
%LET spl_out = &qc_out./files/o_csv;
OPTIONS MISSING=' ';
%csv(data=qc_o_lis, var=usubjid aeterm astdt aeseq, file=L_VT)
OPTIONS &qc_o_old.;
%LET qc_o_f = &qc_out./files/o_csv/listings/l_vt.csv;
%qc_filefind(path=&qc_o_f., find=USUBJID%STR(,)AETERM%STR(,)ASTDT%STR(,)AESEQ, count=1)
%qc_filefind(path=&qc_o_f., find=%STR(S-001,HEADACHE,03JAN2025,1), count=1)
%qc_filefind(path=&qc_o_f., find=%STR(S-001,"Pain, chest",09JAN2025,2), count=1)
%qc_filefind(path=&qc_o_f., find=%STR(S-002,"He said ""no""",11FEB2025,1), count=1)
%qc_filefind(path=&qc_o_f., find=%STR(S-003,,01MAR2025,), count=1)
%qc_filefind(path=&qc_o_f., find=%STR(,), count=6)

%qc_report(csv, 6)
