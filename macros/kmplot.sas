/* PROGRAM   kmplot.sas
   book      Sapling SAS macros: play with %kmplot
   purpose   Draws the Kaplan-Meier curve of each group as PNG and RTF files and returns the numbers
             drawn. Use %km for the Kaplan-Meier estimates in a table; %kmplot computes its own
             curve with PROC LIFETEST. The survival is in percent, drawn as steps, with a mark at
             each censored time. Under the axis is the number at risk at each tick: the subjects
             whose time is that tick or later. With median=yes, the plot also shows the median time
             of each group and its confidence interval (NE: not reached). A record with a missing
             time, group or panel is not used. CNSR 0 is an event and any positive value is a
             censoring, as in ADaM, where the value names the reason of the censoring: a CNSR of 2
             is censored as 1 is. A record used with a missing or negative CNSR stops the macro with
             an ERROR. To draw the figure again without computing, give plot= the out= and par= the
             outpar= of an earlier call.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/kmplot/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas";

/* the example of %kmplot */
* Draws the curves with the number at risk and the median of each group, and keeps the numbers.;
%kmplot(
     data    = adttde
   , columns = t14_2_1_cols
   , time    = aval
   , by      = trt01a
   , median  = yes
   , xlabel  = "Days to the first skin event"
   , file    = &spl_out./figures/f_ttde
   , out     = f_ttde
   , outpar  = f_ttde_par
 )
* Draws the figure again from out= and outpar= of the call before: no median, another label.;
%kmplot(
     plot   = f_ttde
   , par    = f_ttde_par
   , by     = trt01a
   , median = no
   , ylabel = "Subjects without a skin event (%)"
   , file   = &spl_out./figures/f_ttde_again
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=f_ttde (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %kmplot above and run the program again. Its parameters:

   data          The input data set: one record per subject, such as a time-to-event data set.
                 Required unless plot= is given. (required)
   plot          Draw again: the out= of an earlier %kmplot call, changed or not. It is drawn as it
                 is, and no statistic is computed. Give it instead of data=. (optional)
   par           The drawing parameters of an earlier %kmplot call: its outpar=. A drawing parameter
                 given in the call wins over its row of par=. (optional)
   columns       The data set of %columns: it gives the order of the groups and their colours. When
                 not given, the groups come in the order of the data. (optional)
   where         The records to use: a condition in parentheses, such as where = (anl01fl = 'Y')
                 (optional)
   time          The time variable: one numeric variable (time = aval). Required unless plot= is
                 given. (required)
   cnsr          The censoring variable: one numeric variable, 0 for an event and a positive value
                 for a censoring (the ADaM CNSR: 1, 2 ... name the reason). A missing or negative
                 value on a record used stops the macro with an ERROR. (default: CNSR)
   by            The groups: one variable, one curve per group. Required unless par= gives it.
                 (required)
   panel         A variable: one panel per value (panel = sex) (optional)
   atrisk        yes: show the number at risk under the axis (default: yes)
   times         The ticks of the x axis and the times of the number at risk: numbers separated by
                 blanks (times = 0 30 60 90). When not given, the ticks go from 0 by a round step
                 (1, 2, 2.5 or 5 times a power of 10) to the first tick at or after the longest
                 time. (optional)
   median        yes: show the median time of each group and its confidence interval as text in the
                 plot (default: no)
   conftype      The type of the confidence interval of the median, as CONFTYPE= of PROC LIFETEST:
                 linear, log, loglog, asinsqrt or logit (default: linear)
   level         The confidence level of the interval of the median: a number between 0 and 1
                 (default: 0.95)
   xlabel        The label of the x axis: a text in quotes. When not given, the label of time= (or
                 its name). (optional)
   ylabel        The label of the y axis: a text in quotes (default: "Survival (%)")
   ref           Reference lines on the y axis: one value or several, separated by blanks (ref = 0
                 50) (optional)
   file          The output file without its extension: the macro writes <file>.png (300 dpi) and
                 <file>.rtf. Required unless par= gives it. (required)
   width         The width of the figure: a length with its unit (width = 9in) (default: 6.5in)
   height        The height of the figure: a length with its unit (height = 6in) (default: 4.5in)
   out           The name of the data set of the numbers drawn. When not given, they are not kept.
                 (optional)
   outpar        The name of the data set of the drawing parameters, one row each. Give it to par=
                 of a later call to draw the figure again. (optional)
   debug         yes: keep the work data sets _kmplot_* (default: no)
*/
