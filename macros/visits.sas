/* PROGRAM   visits.sas
   book      Sapling SAS macros: play with %visits
   purpose   Gives each record its analysis visit, AVISIT and AVISITN, from the value of its
             variable VISIT. Use %windows when the analysis visit comes from the study day of the
             record. The value of VISIT must match exactly, in upper and lower case. A record whose
             visit is not in visits= gets missing values only when data= does not have AVISIT and
             AVISITN yet. When data= has them already (from an earlier step), a record whose visit
             is not in visits= keeps its old AVISIT and AVISITN: drop them before the call when such
             a record must have none.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/visits/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %visits */
* Copies the ALT records that are not derived, without an analysis visit.;
DATA lb;
  SET adlb;
  WHERE paramcd = 'ALT' AND MISSING(dtype);
  KEEP usubjid paramcd visit aval;
RUN;
* Maps each collected visit to its analysis visit and its number: SCREENING 1 is the Baseline.;
%visits(
     data   = lb
   , visits = "SCREENING 1" 0  "Baseline"
            # "WEEK 2"      2  "Week 2"
            # "WEEK 4"      4  "Week 4"
            # "WEEK 6"      6  "Week 6"
            # "WEEK 8"      8  "Week 8"
            # "WEEK 12"     12 "Week 12"
            # "WEEK 16"     16 "Week 16"
            # "WEEK 20"     20 "Week 20"
            # "WEEK 24"     24 "Week 24"
            # "WEEK 26"     26 "Week 26"
 )

/* Try it: change the call of %visits above and run the program again. Its parameters:

   data          The data set to change in place, with the variable VISIT, such as adlb (required)
   visits        The visits, separated by #. Each visit is "VISIT" AVISITN "AVISIT": the value of
                 VISIT in quotes, then the analysis visit as a number and as a text (# "WEEK 2" 2
                 "Week 2"). (required)
*/
