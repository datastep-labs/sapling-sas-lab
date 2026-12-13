/* PROGRAM   adam_check.sas
   book      Sapling SAS macros: play with %adam_check
   purpose   Checks structural invariants of the single period data sets produced by this library.
             Reviews keys, treatment order, observed source uniqueness, parameter maps, relative
             days and optional baseline and visit controls. These focused checks supplement study
             rules and a full conformance review.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/adam_check/
   data      Synthetic records created below. Load Sapling before the call. */

/* the example of %adam_check */
DATA ex_check;
  studyid = 'DEMO';
  usubjid = '01';
  subjid  = '01';
  siteid  = 'A';
  age     = 61;
  ageu    = 'YEARS';
  sex     = 'F';
  race    = 'ASIAN';
  arm     = 'Active';
  trt01p  = arm;
  trt01a  = arm;
  trtsdt  = '01MAR2024'D;
  trtedt  = '31MAR2024'D;
RUN;
* Check unique subject keys and treatment dates.;
%adam_check(
      data = work.ex_check
    , kind = ADSL
    , out  = ex_checked
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ex_checked (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %adam_check above and run the program again. Its parameters:

   data          The analysis data set to check (required)
   kind          ADSL, BDS for numeric, BDSC for character or ADAE (required)
   changes       yes: check numeric BASE, ABLFL, CHG and PCHG (default: no)
   visitqc       yes: check visit assignment and ANL01FL (default: no)
   out           A separate output data set (required)
   debug         yes: keep the work data sets _adam_check_* (default: no)
*/
