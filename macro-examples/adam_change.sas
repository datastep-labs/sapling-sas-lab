/* PROGRAM   adam_change.sas
   book      Sapling SAS macros: play with %adam_change
   purpose   Selects the latest eligible nonmissing baseline per group. A tie uses the highest
             sequence. The caller defines baseline and change eligibility separately. Carries the
             observed baseline to every record and derives change on eligible nonbaseline rows. Does
             not divide by zero.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/adam_change/
   data      Synthetic records created below. Load Sapling before the call. */

/* the example of %adam_change */
DATA ex_measures;
  studyid = 'DEMO';
  usubjid = '01';
  paramcd = 'SBP';
  DO aseq = 1 TO 3;
    ady  = CHOOSEN(aseq, -1, 7, 9);
    adt  = CHOOSEN(aseq, '29FEB2024'D, '07MAR2024'D, '09MAR2024'D);
    aval = CHOOSEN(aseq, 120, 132, 117);
    OUTPUT;
  END;
RUN;
* Use the last pre-treatment result for post-treatment changes.;
%adam_change(
      data  = work.ex_measures
    , where = (NOT MISSING(ady) AND ady < 0)
    , post  = (ady > 0)
    , out   = ex_change
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ex_change (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %adam_change above and run the program again. Its parameters:

   data          Observed numeric BDS data with AVAL (required)
   where         Condition identifying eligible baseline records (required)
   by            Grouping keys, including any period and baseline type (default: studyid usubjid
                 paramcd)
   date          Numeric order variable such as adt or adtm (default: adt)
   seq           Numeric sequence breaking ties on the same date (default: aseq)
   post          Condition specifying the rows for change (required)
   out           A separate output data set (required)
   debug         yes: keep the work data sets _adam_change_* (default: no)
*/
