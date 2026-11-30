/* PROGRAM   summarize_groups.sas
   book      Sapling SAS macros: play with %summarize_groups
   purpose   Returns one record per group with the sum, mean, largest or smallest value of each
             variable over the group. Use %summarize to add a summary of each subject's records to
             another data set. A missing value of a BY variable is a group of its own. A sum or a
             mean of only missing values is missing.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/summarize_groups/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %summarize_groups */
* Takes the largest AVAL and the smallest CHG of each subject and parameter: one record each.;
%summarize_groups(
     data  = advs
   , by    = usubjid paramcd
   , vars  = aval chg
   , stats = max min
   , out   = vs_extremes
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=vs_extremes (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %summarize_groups above and run the program again. Its parameters:

   data          The input data set. When a value is not a variable yet (a condition as 0 or 1),
                 make it first in a DATA step. (required)
   by            The groups: one variable or several, separated by blanks (by = usubjid paramcd)
                 (required)
   vars          The numeric variables to summarize, separated by blanks (required)
   stats         One statistic for each variable of vars=, in the same order, separated by blanks:
                 sum, mean, max or min (stats = sum max) (required)
   out           The name of the data set it writes (required)
*/
