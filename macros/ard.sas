/* PROGRAM   ard.sas
   book      Sapling SAS macros: play with %ard
   purpose   Writes every number of a table to a CSV file, the numbers file. Use %csv for the
             records of a listing or the numbers of a figure. The numbers file has one line per
             number: the result it comes from, its statistic, the values of its groups, and the
             number as stored and as printed. The number as stored is the value written with the
             format BEST32.: at most 15 significant digits and at most 14 decimals, the digits after
             them cut, not rounded (664/9 is 73.7777777777777); the number as printed is the TEXT of
             the result. It reads the results, never the printed page, so that a second program, in
             SAS or R, can compare its numbers with this file. - With columns=, the first lines are
             the N of each column (the result N). - A number has the values of at most five groups
             (g1_value to g5_value), in the order of GROUPS.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/ard/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas";

/* the example of %ard */
* Writes every number of the table and each column N to one CSV file: the raw value and the text.;
%ard(data=t14_2_1, columns=t14_2_1_cols, file=t14_2_1)

/* Try it: change the call of %ard above and run the program again. Its parameters:

   data          The stacked results (out= of %stack) (required)
   columns       The columns (out= of %columns). When given, the N of each column comes first, as
                 the result N. (optional)
   file          The name of the numbers file, without its extension. When not given, it is the name
                 of the program that %study set; without %study, file= is required. (optional)
*/
