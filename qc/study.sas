/* Sapling SAS lab | Check %study | 1.11.0
   A study set up without an error: the begin and end lines

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   SPL_STUDY VTSTUDY2 and SPL_PROGRAM t_two; a clean log with the begin and the end line
   of %study (the generic requirement G02) and no work data set left (G03).
   Basis
   The parameters of the call, read back.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/study.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/study.sas
*/
%INCLUDE "_checks.sas";
%qc_open(study)

/* Run the macro and compare its output with the expected values. */
%LET qc_o_old2 = LS=%SYSFUNC(GETOPTION(LS)) PS=%SYSFUNC(GETOPTION(PS)) %SYSFUNC(GETOPTION(DATE)) %SYSFUNC(GETOPTION(NUMBER)) %SYSFUNC(GETOPTION(CENTER)) VALIDVARNAME=%SYSFUNC(GETOPTION(VALIDVARNAME)) %SYSFUNC(GETOPTION(FMTERR)) MISSING="%SYSFUNC(GETOPTION(MISSING))";
%study(VTSTUDY2, program=t_two, adam=&qc_out./files, out=&qc_out./files/st2)
%qc_value(got=&spl_study., expect=VTSTUDY2, what=SPL_STUDY)
%qc_value(got=&spl_program., expect=t_two, what=SPL_PROGRAM)
OPTIONS &qc_o_old2. FORMDLIM='';
LIBNAME adam CLEAR;

%qc_report(study, 2)
