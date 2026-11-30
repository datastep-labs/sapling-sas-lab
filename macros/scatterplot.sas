/* PROGRAM   scatterplot.sas
   book      Sapling SAS macros: play with %scatterplot
   purpose   Draws the values of two variables against each other as PNG and RTF files and returns
             the numbers drawn. Use %profileplot for the values of each subject over time. Typical
             uses are a shift plot of the baseline and post-baseline values, or two measures of a
             subject. Each group has its own colour and marker. With fit=linear, the least squares
             line of each group is drawn, and its slope, intercept and R-square are in out=. With
             fit=loess, the loess curve of SGPLOT is drawn; SGPLOT chooses its smoothing, and the
             curve is not in out=. With identity=yes, the line y = x is drawn. A record with a
             missing x, y, group or panel is not used. To draw the figure again without computing,
             give plot= the out= and par= the outpar= of an earlier call.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/scatterplot/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas";

/* the example of %scatterplot */
* Draws the ALT at Week 24 against its baseline, with the line where the two are equal.;
%scatterplot(
     data     = adlb
   , columns  = t14_2_1_cols
   , where    = (paramcd = 'ALT' AND avisit = 'Week 24')
   , x        = base
   , y        = aval
   , by       = trt01a
   , identity = yes
   , file     = &spl_out./figures/f_alt_scat
   , out      = f_alt_scat
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=f_alt_scat (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %scatterplot above and run the program again. Its parameters:

   data          The input data set: one record per point (required)
   plot          Draw again: the out= of an earlier %scatterplot call, changed or not. It is drawn
                 as it is, and no statistic is computed. Give it instead of data=. (optional)
   par           The drawing parameters of an earlier %scatterplot call: its outpar=. A drawing
                 parameter given in the call wins over its row of par=. (optional)
   columns       The data set of %columns: it gives the order of the groups and their colours. When
                 not given, the groups come in the order of the data. (optional)
   where         The records to use: a condition in parentheses, such as where = (anl01fl = 'Y')
                 (optional)
   x             The variable of the x axis: one numeric variable (x = base) (required)
   y             The variable of the y axis: one numeric variable (y = aval) (required)
   by            The groups: one variable, one colour and marker per group (required)
   panel         A variable: one panel per value (panel = sex) (optional)
   fit           The line of each group: none, linear (the least squares line) or loess (default:
                 none)
   identity      yes: draw the line y = x (default: no)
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
   debug         yes: keep the work data sets _scatterplot_* (default: no)
*/
