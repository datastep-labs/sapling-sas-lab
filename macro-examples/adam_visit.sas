/* PROGRAM   adam_visit.sas
   book      Sapling SAS macros: play with %adam_visit
   purpose   Maps analysis days to disjoint inclusive windows supplied by the caller. Marks one
             eligible record closest to target per group and window. The caller chooses earlier or
             later for equidistant days. Within one day the smaller sequence wins. Days -1 and 1 are
             one day apart. Retains every input record.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/adam_visit/
   data      Synthetic records created below. Load Sapling before the call. */

/* the example of %adam_visit */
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
DATA ex_windows;
  avisit   = 'Week 1';
  avisitn  = 1;
  awlo     = 6;
  awhi     = 10;
  awtarget = 8;
RUN;
* Resolve a tie between Days 7 and 9 in favour of Day 9.;
%adam_visit(
      data  = work.ex_measures
    , from  = work.ex_windows
    , where = (NOT MISSING(aval))
    , tie   = later
    , out   = ex_visits
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ex_visits (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %adam_visit above and run the program again. Its parameters:

   data          BDS records with ADY (required)
   from          Windows with AVISIT, AVISITN, AWLO, AWHI and AWTARGET (required)
   where         Condition identifying eligible analysis records (required)
   by            Group columns, including any analysis strata (default: studyid usubjid paramcd)
   seq           Numeric sequence used to break same day ties (default: aseq)
   tie           earlier or later for equidistant days (required)
   out           A separate output data set (required)
   debug         yes: keep the work data sets _adam_visit_* (default: no)
*/
