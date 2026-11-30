/* PROGRAM   aeplot.sas
   book      Sapling SAS macros: play with %aeplot
   purpose   Draws the percent and risk difference of each adverse event as PNG and RTF files and
             returns the numbers drawn. Use %barplot for the percents of the categories of one
             variable without a difference. The figure has two panels side by side that share the
             axis of the terms. The left panel shows the percent of the subjects of each group with
             the term, as dots. The right panel shows the risk difference of each group against the
             reference group, with its confidence interval and a line at 0. The flags are those of
             %termflags and the risk differences those of %risk (ci=, level=), so the figure and a
             table made with them cannot differ. The terms are those that reach threshold=, in the
             order of sort=, at most max= of them. To draw the figure again without computing, give
             plot= the out= and par= the outpar= of an earlier call.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/aeplot/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas";

/* the example of %aeplot */
* Draws the percent of each term of 5 percent or more and its risk difference against Placebo.;
%aeplot(
     data      = adae
   , columns   = t14_2_1_cols
   , denom     = adsl
   , where     = (trtemfl = 'Y')
   , term      = aedecod
   , by        = trt01a
   , reference = "Placebo"
   , threshold = 5
   , file      = &spl_out./figures/f_ae_risk
   , out       = f_ae_risk
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=f_ae_risk (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %aeplot above and run the program again. Its parameters:

   data          The input data set: the adverse event records (required)
   plot          Draw again: the out= of an earlier %aeplot call, changed or not. It is drawn as it
                 is, and no statistic is computed. Give it instead of data=. (optional)
   par           The drawing parameters of an earlier %aeplot call: its outpar=. A drawing parameter
                 given in the call wins over its row of par=. (optional)
   columns       The data set of %columns: it gives the order of the groups and their colours. When
                 not given, the groups come in the order of denom=. (optional)
   denom         The population: a data set with one row per subject and the variable of by=
                 (required)
   where         The records to use: a condition in parentheses, such as where = (trtemfl = 'Y')
                 (optional)
   term          The term of a row: one variable of data= (term = aebodsys) (default: AEDECOD)
   by            The groups: one character variable of denom= (required)
   reference     The reference group of the risk difference: a value of by=, in quotes (reference =
                 'Placebo') (required)
   threshold     A percent: only the terms that this percent of the subjects of a group or more
                 have, in at least one group (threshold = 5) (optional)
   sort          The order of the terms from the top: difference (the risk difference of the first
                 group that is not the reference, the largest first), frequency (the percent of all
                 subjects, the largest first) or alphabetical (default: difference)
   ci            The type of the interval of the risk difference, as ci= of %risk (default: wald)
   level         The confidence level: a number between 0 and 1 (default: 0.95)
   max           The most terms to show: a positive whole number. The first terms in the order of
                 sort= are shown. (default: 30)
   xlabel        The heading of the right panel: a text in quotes. When not given, Risk difference
                 (%) with 95% CI, with the level of level=. (optional)
   file          The output file without its extension: the macro writes <file>.png (300 dpi) and
                 <file>.rtf (required)
   width         The width of the figure: a length with its unit (width = 9in) (default: 6.5in)
   height        The height of the figure: a length with its unit (height = 6in) (default: 4.5in)
   out           The name of the data set of the numbers drawn. When not given, they are not kept.
                 (optional)
   outpar        The name of the data set of the drawing parameters, one row each. Give it to par=
                 of a later call to draw the figure again. (optional)
   debug         yes: keep the work data sets _aeplot_* (default: no)
*/
