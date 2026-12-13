/* PROGRAM   lineplot.sas
   book      Sapling SAS macros: play with %lineplot
   purpose   Draws lines through given values, one line per group, as PNG and RTF files and returns
             the numbers drawn. It computes nothing: use it for values computed before (the LS means
             of %lsmeans or %mmrm by visit, a rate by month), and %meanplot to compute the mean of
             the records. The interval of lower= and upper= is drawn as error bars, with the groups
             a little apart on the x axis, or as a band. A row with a missing x, group or panel is
             not used. To draw the figure again without computing, give plot= the out= and par= the
             outpar= of an earlier call.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/lineplot/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns, %meanplot (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas"
  "_examples/meanplot.sas";

/* the example of %lineplot */
* Draws the means that meanplot kept as lines, with a band between the limits.;
%lineplot(
     data    = f_bp_mean
   , columns = t14_2_1_cols
   , x       = x
   , y       = y
   , by      = trt01a
   , panel   = param
   , lower   = lower
   , upper   = upper
   , band    = yes
   , xformat = VISIT.
   , ylabel  = "Mean change from baseline (SE)"
   , ref     = 0
   , file    = &spl_out./figures/f_bp_line
   , out     = f_bp_line
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=f_bp_line (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %lineplot above and run the program again. Its parameters:

   data          The input data set: one row per group and x (required)
   plot          Draw again: the out= of an earlier %lineplot call, changed or not. It is drawn as
                 it is, and no statistic is computed. Give it instead of data=. (optional)
   par           The drawing parameters of an earlier %lineplot call: its outpar=. A drawing
                 parameter given in the call wins over its row of par=. (optional)
   columns       The data set of %columns: it gives the order of the groups and their colours. When
                 not given, the groups come in the order of the data. (optional)
   where         The rows to use: a condition in parentheses, such as where = (paramcd = 'SYSBP')
                 (optional)
   x             The x: one numeric variable (x = avisitn) (required)
   y             The value: one numeric variable (y = estimate) (required)
   by            The groups: one variable, one line per group (required)
   panel         A variable: one panel per value, one under the other, each with its own y axis
                 (panel = paramcd) (optional)
   lower         The lower end of the interval: one numeric variable. Give upper= with it.
                 (optional)
   upper         The upper end of the interval: one numeric variable. Give lower= with it.
                 (optional)
   band          yes: draw the interval as a band; no: as error bars (default: no)
   xformat       The format of the ticks of x, as in a FORMAT statement (xformat = visfmt.). When
                 not given, the format of x. (optional)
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
   debug         yes: keep the work data sets _lineplot_* (default: no)
*/
