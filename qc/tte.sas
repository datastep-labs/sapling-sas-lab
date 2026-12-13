/* Sapling SAS lab | Check %tte | 1.11.0
   The first event, else the latest censoring

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   T1: event 2025-01-03 (the first of two), AVAL 3, CNSR 0; T2 (no event): censored
   2025-03-01, AVAL 60, CNSR 1; T3 (a record without a date): censored 2025-01-20, AVAL
   11, CNSR 1; T4: the event of 2024-12-20 is before the start: ADT 2025-01-01, AVAL 1,
   CNSR 0; T5: 2025-01-07, AVAL 3, CNSR 0. 5 records, PARAMCD TTAE, in the order of the
   subjects, with LASTDT kept.
   Basis
   Hand calculation of the days.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/tte.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/tte.sas
*/
%INCLUDE "_checks.sas";
%qc_open(tte)

/* Subjects for %tte: start TRTSDT, censoring date LASTDT, end of the at-risk period ENDT (T5 has none) */
DATA qc_a_tsl;
  LENGTH usubjid $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trtsdt :YYMMDD10. lastdt :YYMMDD10. endt :YYMMDD10.;
  FORMAT trtsdt lastdt endt DATE9.;
DATALINES4;
T1|2025-01-01|2025-03-01|2025-01-31
T2|2025-01-01|2025-03-01|2025-01-31
T3|2025-01-10|2025-01-20|2025-02-28
T4|2025-01-01|2025-03-01|2025-01-31
T5|2025-01-05|2025-03-01|
;;;;
RUN;

/* Events for %tte: T1 2025-01-05 and 2025-01-03; T2 none; T3 a record without a date; T4 2024-12-20 (before the start) and 2025-02-15 (after the end); T5 2025-01-07 */
DATA qc_a_tev;
  LENGTH usubjid $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ astdt :YYMMDD10. aeseq;
  FORMAT astdt DATE9.;
DATALINES4;
T1|2025-01-05|2
T1|2025-01-03|1
T3||1
T4|2024-12-20|1
T4|2025-02-15|2
T5|2025-01-07|1
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%tte(subjects=qc_a_tsl, events=qc_a_tev, date=astdt, start=trtsdt, censor_date=lastdt, paramcd="TTAE", out=t)
%qc_nobs(data=t, expect=5)
%qc_num(data=t, where=%STR(usubjid = 'T1'), var=adt, expect='03JAN2025'd)
%qc_num(data=t, where=%STR(usubjid = 'T1'), var=aval, expect=3)
%qc_num(data=t, where=%STR(usubjid = 'T1'), var=cnsr, expect=0)
%qc_num(data=t, where=%STR(usubjid = 'T2'), var=aval, expect=60)
%qc_num(data=t, where=%STR(usubjid = 'T2'), var=cnsr, expect=1)
%qc_num(data=t, where=%STR(usubjid = 'T3'), var=aval, expect=11)
%qc_num(data=t, where=%STR(usubjid = 'T3'), var=cnsr, expect=1)
%qc_num(data=t, where=%STR(usubjid = 'T4'), var=adt, expect='01JAN2025'd)
%qc_num(data=t, where=%STR(usubjid = 'T4'), var=aval, expect=1)
%qc_num(data=t, where=%STR(usubjid = 'T4'), var=cnsr, expect=0)
%qc_num(data=t, where=%STR(usubjid = 'T5'), var=aval, expect=3)
%qc_nobs(data=t, where=%STR(paramcd = 'TTAE' and NOT MISSING(lastdt)), expect=5)

%qc_report(tte, 13)
