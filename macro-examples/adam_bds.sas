/* PROGRAM   adam_bds.sas
   book      Sapling SAS macros: play with %adam_bds
   purpose   Builds observed single period BDS records from an SDTM findings domain such as VS or
             LB. The mapping explicitly identifies each analysis parameter by test, standardized
             unit and optionally a qualifier. Accepts one standardized value type per call. Stops on
             duplicate source keys, ambiguous mappings or unmatched records.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/adam_bds/
   data      Synthetic records created below. Load Sapling before the call. */

/* the example of %adam_bds */
DATA ex_sl;
  studyid = 'DEMO';
  usubjid = '01';
  trt01p  = 'Active';
  trt01a  = 'Active';
  trtsdt  = '01MAR2024'D;
  trtedt  = '31MAR2024'D;
RUN;
DATA ex_vs;
  studyid  = 'DEMO';
  usubjid  = '01';
  vsseq    = 3;
  vstestcd = 'SYSBP';
  vsstresn = 132;
  vsstresu = 'mmHg';
  vsdtc    = '2024-03-08';
RUN;
DATA ex_map;
  testcd  = 'SYSBP';
  unit    = 'mmHg';
  paramcd = 'SBP';
  param   = 'Systolic Blood Pressure (mmHg)';
RUN;
* Map an observed result to a parameter with units.;
%adam_bds(
      data   = work.ex_vs
    , from   = work.ex_sl
    , domain = VS
    , map    = ex_map
    , out    = ex_bds
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ex_bds (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %adam_bds above and run the program again. Its parameters:

   data          The input SDTM findings domain (required)
   from          Single period ADSL with TRT01P, TRT01A, TRTSDT and TRTEDT (required)
   where         Condition selecting the findings to map (optional)
   domain        Two letter domain prefix, for example VS or LB (required)
   map           Data set with character TESTCD, UNIT, PARAMCD, PARAM and optionally QUALVAL
                 (required)
   qual          Character qualifier such as vspos to match to QUALVAL (optional)
   kind          Numeric for standard numeric results or character for standard character results
                 (default: numeric)
   out           A separate output data set (required)
   debug         yes: keep the work data sets _adam_bds_* (default: no)
*/
