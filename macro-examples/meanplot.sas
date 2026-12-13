/* PROGRAM   meanplot.sas
   book      Sapling SAS macros: play with %meanplot
   purpose   Draws the mean or median of each group by visit as PNG and RTF files and returns the
             numbers drawn. It computes the statistic from the records; use %lineplot for values
             computed before (the LS means of %mmrm by visit) and %profileplot for the line of each
             subject. The error bars are the SE, the SD or the confidence interval of the mean, or
             Q1 and Q3 of the median. The points of a group are joined by a line, and the groups
             stand a little apart on the x axis so that their bars do not overlap. With ntable=yes,
             the n of each visit and group is shown under the axis. The quantiles are those of PROC
             MEANS with QNTLDEF=5 (R quantile type 2). A record with a missing value, visit, group
             or panel is not used. To draw the figure again without computing, give plot= the out=
             and par= the outpar= of an earlier call.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/meanplot/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas";

/* the example of %meanplot */
* Draws the mean change and its SE at each visit, a panel per parameter, with the n of each point.;
%meanplot(
     data    = advs
   , columns = t14_2_1_cols
   , where   = (paramcd IN ('SYSBP' 'DIABP') AND anl01fl = 'Y' AND avisitn < 99)
   , y       = chg
   , x       = avisitn
   , by      = trt01a
   , panel   = param
   , ntable  = yes
   , xformat = VISIT.
   , ref     = 0
   , file    = &spl_out./figures/f_bp_mean
   , out     = f_bp_mean
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=f_bp_mean (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %meanplot above and run the program again. Its parameters:

   data          The input data set: one record per subject and visit (required)
   plot          Draw again: the out= of an earlier %meanplot call, changed or not. It is drawn as
                 it is, and no statistic is computed. Give it instead of data=. (optional)
   par           The drawing parameters of an earlier %meanplot call: its outpar=. A drawing
                 parameter given in the call wins over its row of par=. (optional)
   columns       The data set of %columns: it gives the order of the groups and their colours. When
                 not given, the groups come in the order of the data. (optional)
   where         The records to use: a condition in parentheses, such as where = (anl01fl = 'Y')
                 (optional)
   y             The variable to summarize: one numeric variable (y = aval) (required)
   x             The visit: one numeric variable (x = avisitn). Its values are the ticks, printed
                 with xformat=. (required)
   by            The groups: one variable, one line per group (required)
   panel         A variable: one panel per value, one under the other, each with its own y axis
                 (panel = paramcd) (optional)
   stat          The statistic: mean or median (default: mean)
   error         The error bars: se, sd or ci for the mean; iqr (Q1 and Q3) for the median; or none
                 (default: se)
   level         The confidence level of error=ci: a number between 0 and 1 (default: 0.95)
   connect       yes: join the points of a group by a line (default: yes)
   ntable        yes: show the n of each visit and group under the axis (default: no)
   xformat       The format of the ticks of x, as in a FORMAT statement (xformat = visfmt.). When
                 not given, the format of x. (optional)
   xlabel        The label of the x axis: a text in quotes. When not given, the label of x= (or its
                 name). (optional)
   ylabel        The label of the y axis: a text in quotes. When not given, the statistic, the error
                 bars and the label of y=. (optional)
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
   debug         yes: keep the work data sets _meanplot_* (default: no)
*/
