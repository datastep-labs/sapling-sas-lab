/* PROGRAM   adam_ae.sas
   book      Sapling SAS macros: play with %adam_ae
   purpose   Builds a single period adverse event analysis data set from AE and ADSL. Keeps AESEQ,
             the original terms and date text. By default no treatment emergent rule is assumed. The
             optional onset rule uses the inclusive interval from first exposure through the
             specified number of days after last exposure. It does not assess worsening or
             causality.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/adam_ae/
   data      Synthetic records created below. Load Sapling before the call. */

/* the example of %adam_ae */
DATA ex_sl;
  studyid = 'DEMO';
  usubjid = '01';
  trt01p  = 'Active';
  trt01a  = 'Active';
  trtsdt  = '01MAR2024'D;
  trtedt  = '31MAR2024'D;
RUN;
DATA ex_ae;
  studyid = 'DEMO';
  usubjid = '01';
  aeseq   = 7;
  aeterm  = 'Example event';
  aestdtc = '2024-04-04';
  aeendtc = '2024-04-05';
RUN;
* Use the prespecified seven day follow up interval.;
%adam_ae(
      data = work.ex_ae
    , from = work.ex_sl
    , days = 7
    , out  = ex_events
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ex_events (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %adam_ae above and run the program again. Its parameters:

   data          AE with AESEQ, AESTDTC and AEENDTC (required)
   from          Single period ADSL with exposure dates (required)
   days          none or a nonnegative integer for the onset window after last exposure (default:
                 none)
   out           A separate output data set (required)
   debug         yes: keep the work data sets _adam_ae_* (default: no)
*/
