/* PROGRAM   stack.sas
   book      Sapling SAS macros: play with %stack
   purpose   Stacks results one under another into one table, a block per result, in the order
             given. Call it before %columns, %ard and %layout, which read the stacked table. A
             result is the data set that a statistics macro writes (%describe, %freq, a test or a
             model): one row per number. Every result has the same variables, the result shape: -
             the group variables, as in the data (TRT01A, AEDECOD, AVISIT ...); VERSUS: the group
             that a difference is made with - GROUPS: the names of the group variables, in their
             order - BLOCK: the label of the block - STAT: the name of the statistic (n, pct, mean,
             pval ...) - VALUE: the number - TEXT: the number as printed A block is the rows of one
             call in the table: the rows of one result, under its label. A DATA step of your own can
             write a result in the same shape. Each variable gets the longest length it has in the
             results, so that no text is cut.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/stack/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas";

/* the example of %stack */
* Stacks four results in the order of the table: RESULT and ORD tell where each row came from.;
%stack(age_describe age_anova sex_freq sex_chisq, out=t14_2_1)
* Stacks the hazard ratios by sex and by age group, for one forest plot.;
%stack(hr_sex hr_age, out=hr_sub)
* Stacks age and the age groups by sex: the results of a table with a page per sex.;
%stack(age_sex agegr_sex, out=t14_1_1)

/* Try it: change the call of %stack above and run the program again. Its parameters:

   results       The results to stack: data set names separated by blanks, in the order of the
                 blocks. Give them first, without a keyword (%stack(a b, out=t)), or as results=
                 (%stack(results=a b, out=t)); a message names them results=. (required)
   out           The name of the stacked table (required)
*/
