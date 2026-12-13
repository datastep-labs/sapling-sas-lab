/* PROGRAM   adam_compare.sas
   book      Sapling SAS macros: play with %adam_compare
   purpose   Compares specified columns of two independent data sets by a complete unique key.
             Returns a result for each key, including missing or duplicate keys and records present
             on just one side. Numeric values use an absolute tolerance. Character and special
             missing values compare exactly under SAS equality. Two empty inputs fail.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/adam_compare/
   data      Synthetic records created below. Load Sapling before the call. */

/* the example of %adam_compare */
DATA ex_prod;
  usubjid = '01';
  count   = 3;
  OUTPUT;
  usubjid = '02';
  count   = 6;
  OUTPUT;
RUN;
DATA ex_ref;
  usubjid = '01';
  count   = 4;
RUN;
* Identify the changed count and the missing second subject.;
%adam_compare(
      data = work.ex_prod
    , from = work.ex_ref
    , by   = usubjid
    , vars = count
    , out  = ex_diffs
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ex_diffs (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %adam_compare above and run the program again. Its parameters:

   data          Production data set (required)
   from          Independently programmed reference data set (required)
   by            Complete keys in matching order, separated by blanks (required)
   vars          Analysis variables to check, excluding the keys (required)
   tol           Absolute numeric tolerance, zero means exact (default: 0)
   out           A separate output data set (required)
   debug         yes: keep the work data sets _adam_compare_* (default: no)
*/
