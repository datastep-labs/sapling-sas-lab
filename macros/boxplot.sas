/* PROGRAM   boxplot.sas
   book      Sapling SAS macros: play with %boxplot
   purpose   Draws box plots of a variable in each group as PNG and RTF files and returns the
             numbers drawn. Use %meanplot for the mean and its error bars only. With x=, there is
             one box per group at each visit. The box goes from Q1 to Q3, with a line at the median
             and a marker at the mean. The whiskers go to the most extreme values within 1.5 times
             the interquartile range of the box; the values beyond them are outliers. The quantiles
             are those of PROC MEANS with QNTLDEF=5 and of VBOX (its default PERCENTILE=5; R
             quantile type 2). A record with a missing value, category, group or panel is not used.
             To draw the figure again without computing, give plot= the out= and par= the outpar= of
             an earlier call.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/boxplot/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas";

/* the example of %boxplot */
* Draws a box of the change of the systolic blood pressure at each visit for each group.;
%boxplot(
     data    = advs
   , columns = t14_2_1_cols
   , where   = (paramcd = 'SYSBP' AND anl01fl = 'Y' AND avisitn IN (4 12 24))
   , y       = chg
   , x       = avisitn
   , by      = trt01a
   , xformat = VISIT.
   , ref     = 0
   , file    = &spl_out./figures/f_sbp_box
   , out     = f_sbp_box
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=f_sbp_box (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %boxplot above and run the program again. Its parameters:

   data          The input data set: one record per value (required)
   plot          Draw again: the out= of an earlier %boxplot call, changed or not. It is drawn as it
                 is, and no statistic is computed. Give it instead of data=. (optional)
   par           The drawing parameters of an earlier %boxplot call: its outpar=. A drawing
                 parameter given in the call wins over its row of par=. (optional)
   columns       The data set of %columns: it gives the order of the groups and their colours. When
                 not given, the groups come in the order of the data. (optional)
   where         The records to use: a condition in parentheses, such as where = (anl01fl = 'Y')
                 (optional)
   y             The variable of the boxes: one numeric variable (y = aval) (required)
   x             The category of the x axis: one variable, such as the visit (x = avisitn). When not
                 given, there is one box per group. (optional)
   by            The groups: one variable, one box per group (required)
   panel         A variable: one panel per value, one under the other, each with its own y axis
                 (panel = paramcd) (optional)
   outliers      yes: show the values beyond the whiskers as markers (default: yes)
   mean          yes: show the mean as a marker in the box (default: yes)
   xformat       The format of the categories of x, as in a FORMAT statement (xformat = visfmt.).
                 When not given, the format of x. (optional)
   xlabel        The label of the x axis: a text in quotes. When not given, the label of x= (or its
                 name). (optional)
   ylabel        The label of the y axis: a text in quotes. When not given, the label of y= (or its
                 name). (optional)
   ref           Reference lines on the y axis: one value or several, separated by blanks (ref = 0
                 50) (optional)
   file          The output file without its extension: the macro writes <file>.png (300 dpi) and
                 <file>.rtf (required)
   width         The width of the figure: a length with its unit (width = 9in) (default: 6.5in)
   height        The height of the figure: a length with its unit (height = 6in) (default: 4.5in)
   out           The name of the data set of the numbers drawn. When not given, they are not kept.
                 (optional)
   outpar        The name of the data set of the drawing parameters, one row each. Give it to par=
                 of a later call to draw the figure again. (optional)
   debug         yes: keep the work data sets _boxplot_* (default: no)
*/
