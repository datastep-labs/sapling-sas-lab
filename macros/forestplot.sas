/* PROGRAM   forestplot.sas
   book      Sapling SAS macros: play with %forestplot
   purpose   Draws a forest plot of estimates in subgroups as PNG and RTF files and returns the
             numbers drawn. It computes no statistic: it draws a result of %cox, %logistic,
             %rateratio, %lsmeans or %risk called with within=, so the figure and the table of the
             same result cannot differ. A result is the data set a statistics macro writes, one row
             per number. For the test of the treatment-by-subgroup interaction, use the
             %interaction_* macros. Each factor of within= has a heading row, with one row per level
             under it. The estimate is a marker and its confidence interval a bar; a line marks no
             difference. A ratio has a log axis (scale=log). With text=yes, the estimate and its
             limits are also written as text at the right. To draw the figure again without
             computing, give plot= the out= and par= the outpar= of an earlier call.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/forestplot/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas";

/* the example of %forestplot */
* Draws the hazard ratios of each subgroup on a log scale, with the reference line at 1.;
%forestplot(
     data     = hr_sub
   , columns  = t14_2_1_cols
   , estimate = hr
   , within   = sex agegr1
   , by       = trt01a
   , scale    = log
   , ref      = 1
   , file     = &spl_out./figures/f_hr_sub
   , out      = f_hr_sub
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=f_hr_sub (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %forestplot above and run the program again. Its parameters:

   data          The input data set: a result (rows of STAT and VALUE) of a comparison called with
                 within=, with the variables of within= (required)
   plot          Draw again: the out= of an earlier %forestplot call, changed or not. It is drawn as
                 it is, and no statistic is computed. Give it instead of data=. (optional)
   par           The drawing parameters of an earlier %forestplot call: its outpar=. A drawing
                 parameter given in the call wins over its row of par=. (optional)
   columns       The data set of %columns: it gives the order of the groups and their colours. When
                 not given, the groups come in the order of the data. (optional)
   where         The rows of the result to use: a condition in parentheses, such as where = (versus
                 = 'Placebo') (optional)
   estimate      The statistic of the estimate: a value of STAT, such as hr, or, irr, rr, rd or diff
                 (required)
   lower         The statistic of the lower limit: a value of STAT (default: lcl)
   upper         The statistic of the upper limit: a value of STAT (default: ucl)
   within        The factors: variables of the result separated by blanks, one per factor, in the
                 order of the rows (within = sex agegr1). A row belongs to the first of them that
                 has a value. (required)
   group         A variable with the heading of each factor. When not given, the heading is the
                 label of the variable of within=. (optional)
   by            The group of a pair: a variable of the result. When the result has VERSUS, the pair
                 is the group of by= against VERSUS. Each pair has its own colour. (optional)
   scale         The scale of the x axis: log (for a ratio) or linear (for a difference) (default:
                 log)
   text          yes: write the estimate and its limits, as "estimate (lower, upper)", at the right
                 under the name of the statistic, with the n when the result has a statistic n
                 (default: yes)
   xlabel        The label of the x axis: a text in quotes (default: "Estimate (95% CI)")
   ref           The line of no difference on the x axis: one value, 1 for a ratio or 0 for a
                 difference (default: 1)
   file          The output file without its extension: the macro writes <file>.png (300 dpi) and
                 <file>.rtf (required)
   width         The width of the figure: a length with its unit (width = 9in) (default: 6.5in)
   height        The height of the figure: a length with its unit (height = 6in) (default: 4.5in)
   out           The name of the data set of the numbers drawn. When not given, they are not kept.
                 (optional)
   outpar        The name of the data set of the drawing parameters, one row each. Give it to par=
                 of a later call to draw the figure again. (optional)
   debug         yes: keep the work data sets _forestplot_* (default: no)
*/
