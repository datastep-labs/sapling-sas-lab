/* PROGRAM   adam_adsl.sas
   book      Sapling SAS macros: play with %adam_adsl
   purpose   Builds a single period subject data set from DM and qualifying EX records. Keeps every
             DM subject and separate planned and actual treatments. The caller specifies which EX
             records count, including the rule for placebo. Optional SAFFL uses that same rule.
             Exposure dates must be complete.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/adam_adsl/
   data      Synthetic records created below. Load Sapling before the call. */

/* the example of %adam_adsl */
DATA ex_dm;
  studyid = 'DEMO';
  siteid  = '01';
  age     = 61;
  ageu    = 'YEARS';
  sex     = 'F';
  race    = 'ASIAN';
  arm     = 'Active';
  actarm  = arm;
  usubjid = 'DEMO-01';
  subjid  = '01';
  OUTPUT;
  usubjid = 'DEMO-02';
  subjid  = '02';
  OUTPUT;
RUN;
DATA ex_dose;
  studyid = 'DEMO';
  usubjid = 'DEMO-01';
  exseq   = 1;
  exdose  = 2;
  exstdtc = '2024-03-01';
  exendtc = '2024-03-14';
RUN;
* Keep both subjects and flag only the exposed subject.;
%adam_adsl(
      data   = work.ex_dm
    , from   = work.ex_dose
    , where  = (exdose > 0)
    , safety = exposed
    , out    = ex_subjects
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ex_subjects (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %adam_adsl above and run the program again. Its parameters:

   data          DM with the required ADSL demographic variables (required)
   from          EX with EXSEQ, EXSTDTC and EXENDTC (required)
   where         Condition selecting qualifying EX records, including any placebo rule (required)
   planned       Character source of planned treatment in DM (default: arm)
   actual        Character source of actual treatment in DM (default: actarm)
   endrule       require: a complete end date or start: use the start when the end is absent
                 (default: require)
   safety        none or exposed to derive SAFFL from qualifying EX (default: none)
   out           A separate output data set (required)
   debug         yes: keep the work data sets _adam_adsl_* (default: no)
*/
