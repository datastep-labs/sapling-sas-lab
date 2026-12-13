/* PROGRAM   barplot.sas
   book      Sapling SAS macros: play with %barplot
   purpose   Draws bars of the percent of each category by group as PNG and RTF files and returns
             the numbers drawn. Use %aeplot for adverse events with their risk differences. With
             denom=, a bar is the percent of the subjects of the group in the population, and a
             subject counts once in a category; without it, the percent of the records of the group.
             stat=count gives the count instead of the percent. The groups stand side by side, or
             stacked in one bar with stacked=yes; the value is written on each bar. A record with a
             missing category, group or panel is not used. To draw the figure again without
             computing, give plot= the out= and par= the outpar= of an earlier call.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/barplot/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas";

/* the example of %barplot */
* Draws the percent of the subjects with each severity in each group, of the N of denom=.;
%barplot(
     data    = adae
   , columns = t14_2_1_cols
   , denom   = adsl
   , where   = (trtemfl = 'Y')
   , var     = aesev
   , by      = trt01a
   , file    = &spl_out./figures/f_ae_sev
   , out     = f_ae_sev
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=f_ae_sev (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %barplot above and run the program again. Its parameters:

   data          The input data set: one record per subject and category, or per event (required)
   plot          Draw again: the out= of an earlier %barplot call, changed or not. It is drawn as it
                 is, and no statistic is computed. Give it instead of data=. (optional)
   par           The drawing parameters of an earlier %barplot call: its outpar=. A drawing
                 parameter given in the call wins over its row of par=. (optional)
   columns       The data set of %columns: it gives the order of the groups and their colours. When
                 not given, the groups come in the order of the data. (optional)
   denom         The population: a data set with one row per subject (USUBJID) and the variable of
                 by=. Its subjects in a group are the N of the percent. When not given, the N is the
                 records of the group. (optional)
   where         The records to use: a condition in parentheses, such as where = (anl01fl = 'Y')
                 (optional)
   var           The category: one variable (var = aesev) (required)
   by            The groups: one variable, one colour per group (required)
   panel         A variable: one panel per value (panel = sex) (optional)
   stat          The statistic of a bar: percent or count (default: percent)
   stacked       yes: stack the groups in one bar (default: no)
   labels        yes: write the value on each bar (default: yes)
   xlabel        The label of the x axis: a text in quotes. When not given, the label of var= (or
                 its name). (optional)
   ylabel        The label of the y axis: a text in quotes. When not given, Subjects (%) or Records
                 (%) for a percent, Subjects or Records for a count. (optional)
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
   debug         yes: keep the work data sets _barplot_* (default: no)
*/
