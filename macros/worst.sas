/* PROGRAM   worst.sas
   book      Sapling SAS macros: play with %worst
   purpose   Keeps the records of each subject at its worst level, such as the highest severity or
             toxicity grade. Use it before %freq, so that %freq counts each subject once in each
             row, at its worst level; the macro computes no statistic. The worst level is the value
             of var= that comes last in levels= (levels= goes from the least to the most severe).
             The macro looks for it for each subject in each row of by=, or in all the records of
             the subject when by= is not given. A record whose value is not in levels=, such as a
             missing grade, is never the worst and is left out. When a subject has several records
             at its worst level, all of them stay.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/worst/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %worst */
* Keeps the records of each subject and term at the worst severity, the last value of levels=.;
%worst(
     data   = adae
   , where  = (trtemfl = 'Y')
   , var    = aesev
   , by     = aebodsys aedecod
   , levels = 'MILD' 'MODERATE' 'SEVERE'
   , out    = ae_worst
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ae_worst (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %worst above and run the program again. Its parameters:

   data          The input data set: the records, with USUBJID (required)
   where         The records to use: a condition in parentheses, such as where = (trtemfl = 'Y')
                 (optional)
   var           The graded variable: one variable, character or numeric (var = aesev) (required)
   by            The variables of a row: one or several, separated by blanks (by = aebodsys
                 aedecod). The macro keeps the worst records of each subject in each row. When not
                 given, the worst of all the records of the subject. (optional)
   levels        The values of var= from the least to the most severe, separated by blanks: texts in
                 quotes, numbers without (levels = 'MILD' 'MODERATE' 'SEVERE') (required)
   out           The name of the data set of the records kept (required)
   debug         yes: keep the work data sets _worst_* (default: no)
*/
