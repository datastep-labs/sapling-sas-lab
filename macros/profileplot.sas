/* PROGRAM   profileplot.sas
   book      Sapling SAS macros: play with %profileplot
   purpose   Draws one line per subject through its values by visit as PNG and RTF files and returns
             the numbers drawn. Use %meanplot for the mean of each group alone, with error bars.
             Each line is thin, in the colour and line pattern of the group of the subject. With
             mean=yes, the mean of each group at each visit is also drawn, as a thick line with
             markers. A record with a missing visit, value, group or panel is not used. To draw the
             figure again without computing, give plot= the out= and par= the outpar= of an earlier
             call.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/profileplot/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas";

/* the example of %profileplot */
* Draws the ALT of each subject over the study days: one line per subject, no mean.;
%profileplot(
     data    = adlb
   , columns = t14_2_1_cols
   , where   = (paramcd = 'ALT' AND anl01fl = 'Y' AND MISSING(dtype))
   , x       = ady
   , y       = aval
   , by      = trt01a
   , mean    = no
   , file    = &spl_out./figures/f_alt_prof
   , out     = f_alt_prof
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=f_alt_prof (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %profileplot above and run the program again. Its parameters:

   data          The input data set: one record per subject and visit (required)
   plot          Draw again: the out= of an earlier %profileplot call, changed or not. It is drawn
                 as it is, and no statistic is computed. Give it instead of data=. (optional)
   par           The drawing parameters of an earlier %profileplot call: its outpar=. A drawing
                 parameter given in the call wins over its row of par=. (optional)
   columns       The data set of %columns: it gives the order of the groups and their colours. When
                 not given, the groups come in the order of the data. (optional)
   where         The records to use: a condition in parentheses, such as where = (anl01fl = 'Y')
                 (optional)
   x             The visit: one numeric variable (x = avisitn or x = ady) (required)
   y             The value: one numeric variable (y = aval) (required)
   subject       The subject: one variable, one line per subject (default: USUBJID)
   by            The groups: one variable, one colour per group (required)
   panel         A variable: one panel per value, one under the other, each with its own y axis
                 (panel = paramcd) (optional)
   mean          yes: also draw the mean of each group as a thick line (default: no)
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
   debug         yes: keep the work data sets _profileplot_* (default: no)
*/
