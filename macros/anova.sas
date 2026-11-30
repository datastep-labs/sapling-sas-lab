/* PROGRAM   anova.sas
   book      Sapling SAS macros: play with %anova
   purpose   Returns the p-value of the F test of a one-way analysis of variance of a variable
             between the groups. Use %ttest or %wilcoxon to compare pairs of groups, and %ancova
             when the model has covariates. The macro writes a result: a data set with one row per
             number (the result shape, see %stack). The model is var= by by= (PROC GLM). The p-value
             is that of the model, one test of all the groups together. A record with a missing
             value or a missing group is not used.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/anova/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %anova */
* Tests age across the three groups: one row, the p value of the F test.;
%anova(
     data  = adsl
   , var   = age
   , by    = trt01a
   , label = "Age (years)"
   , out   = age_anova
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=age_anova (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %anova above and run the program again. Its parameters:

   data          The input data set (required)
   where         The records to use: a condition in parentheses, such as where = (anl01fl = 'Y')
                 (optional)
   var           The variable to analyse: one numeric variable (required)
   by            The groups to compare: one variable (required)
   stats         The statistic with its pattern of the printed number: pval (default: pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _anova_* (default: no)
*/
