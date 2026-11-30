/* PROGRAM   termflags.sas
   book      Sapling SAS macros: play with %termflags
   purpose   Returns one record per subject and term, with a flag that says whether the subject has
             the term. Use it before %risk to compare the groups on the subjects with a term; %freq
             counts the subjects but gives no flag per subject. The macro computes no statistic. A
             term is each combination of the values of terms= in the records. FLAG is "Y" when the
             subject has a record of the term and "N" when not. The subjects are those of denom=: a
             subject with a record who is not in denom= is left out. Then %risk compares the groups
             on FLAG within each term (within= the variables of terms=), with the subjects of each
             group as the denominator.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/termflags/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %termflags */
* Flags each subject for each term that reaches 5 percent: FLAG is Y with the term, N without.;
%termflags(
     data      = adae
   , denom     = adsl
   , where     = (trtemfl = 'Y')
   , terms     = aebodsys aedecod
   , by        = trt01a
   , threshold = 5
   , out       = ae_flags
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ae_flags (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %termflags above and run the program again. Its parameters:

   data          The input data set: the records of the events, with USUBJID (required)
   denom         The subjects of the groups: a data set with one row per subject (the population),
                 with USUBJID and the variable of by= (required)
   where         The records to use: a condition in parentheses, such as where = (trtemfl = 'Y')
                 (optional)
   terms         The variables of a row: one or several, separated by blanks, nested in their order
                 (terms = aebodsys aedecod: a term within its class). When not given, one row of all
                 the records, such as "any event" of an overview table. (optional)
   by            The groups: one variable of denom= (required)
   threshold     A percent (threshold = 5): keep only the terms with this percent of the subjects or
                 more in at least one group. The macro compares the percent itself, not its rounded
                 text. It needs terms=. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _termflags_* (default: no)
*/
