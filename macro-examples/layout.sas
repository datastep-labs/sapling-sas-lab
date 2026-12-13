/* PROGRAM   layout.sas
   book      Sapling SAS macros: play with %layout
   purpose   Returns the display data set of a table: one row per printed line and one column per
             group. %print prints it; %table runs %columns, %ard, %layout and %print in one call.
             The display data set is the table as the shells show it: each row a printed line, each
             cell a text. %layout computes nothing: every number is the TEXT of a result. The rows:
             - Each block starts with its label, with a blank row between two blocks. - The levels
             of the groups other than the column variable are indented by two blanks each: a term
             under its class, a visit under its parameter, vs B under A. - The levels are in the
             order of their numeric twin (AVISITN for AVISIT, PARAMN for PARAMCD: the name with an N
             added), else of their values. A level of PARAMCD shows its PARAM. - A frequency block
             (only the statistics n, pct, events, lcl and ucl) has one line per category. Any other
             block has one line per kind of statistic, by the line table below. - The p-value of
             each category (a test of each term, in a block of the same label) stands in the row of
             its category. - A result has at most four groups besides the column variable and the
             page variable. The columns: - C1 ... Cn: one column per group, with its header and N
             from %columns. - C99, All groups: the numbers of a result without the column variable,
             such as a p-value of all groups. The line table: each line by its order and its label,
             then its template. - line 0 (a category of a frequency block): {n} {pct} {events}
             ({lcl}, {ucl}) - line 1 (n): {n} - line 2 (Events): {events} - line 2.5
             (Patient-years): {exposure} - line 3 (Mean (SD)): {mean} ({sd}) [{se}]. With se and no
             sd the label is Mean (SE); with both, Mean (SD) [SE]. - line 4 (Median): {median} -
             line 5 (Q1, Q3): {q1}, {q3} - line 6 (Min, Max): {min}, {max} - line 7 (LS mean (SE)):
             {lsmean} ({lsmean_se}) - line 8 (Difference (SE)): {diff} ({diff_se}) - line 9 (the
             estimate, labelled by its STAT): {estimate}. The labels: STAT hr: Hazard ratio; STAT
             or: Odds ratio; STAT irr: Rate ratio; STAT rd: Risk difference; STAT rr: Relative risk;
             STAT rate: Rate per 100 patient-years; STAT estimate: Estimate. - line 10 (Confidence
             interval): ({lcl}, {ucl}) - line 11 (p-value): {pval} - line 11.5 (Adjusted p-value):
             {padj} - line 12 (any other STAT, labelled by its name): {value} In a template: - A
             part that is missing leaves out its piece with its brackets or its comma: a confidence
             interval without its upper limit prints the lower limit alone. - A TEXT that has the
             brackets of its piece already is not bracketed twice. - The counts of a frequency block
             are right aligned to the widest count. The setup (setup=): - The global macro variable
             keeps the parameters of %print for out=: data=, by=row, var=c:, together=grp and
             label=row=" " with the labels of label=; also page=, rows=, file= and nodata= when they
             are given to %layout. A NOTE in the log shows it. - %print(&name.) prints the display
             data set again after a change. A parameter that is not in the setup is added after it:
             %print(&name., file=...). - A parameter that is in the setup cannot be given again, as
             SAS stops a call that has a keyword twice: give it to %layout, or write the whole
             %print call. When data= has no row, the display data set has no row, and %print prints
             the text of nodata=.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/layout/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas";

/* the example of %layout */
* Makes the display data set: one row per printed line, one column per group, sex by its labels.;
%layout(
     data    = t14_2_1
   , columns = t14_2_1_cols
   , var     = trt01a
   , format  = sex $sexf.
   , file    = &spl_out./tlf/t14_2_1
   , setup   = t14_2_1_print
   , out     = t14_2_1_display
 )
* Makes one page per sex: SEX and HEAD_C1 to HEAD_C4 hold the page and the N of each column on it.;
%layout(
     data    = t14_1_1
   , columns = t14_1_1_cols
   , var     = trt01a
   , page    = sex
   , format  = sex $sexf.
   , file    = &spl_out./tlf/t14_1_1
   , setup   = t14_1_1_print
   , out     = t14_1_1_display
 )
* Puts label= and rows= into the setup: the last column is labelled p value, 30 rows a page.;
%layout(
     data    = t14_2_1
   , columns = t14_2_1_cols
   , var     = trt01a
   , format  = sex $sexf.
   , label   = c99="p-value"
   , rows    = 30
   , file    = &spl_out./tlf/t14_2_1_label
   , setup   = t14_2_1_label_print
   , out     = t14_2_1_label_display
 )
* Prints the display data set again with the call that the setup keeps.;
%print(&t14_2_1_label_print.)
* Counts the severe events of the subjects under 50: there is none, so the result has no row.;
%freq(
     data  = adae
   , denom = adsl
   , where = (aesev = 'SEVERE' AND age < 50)
   , var   = aedecod
   , by    = trt01a
   , out   = t_sev50
 )
* Gives nodata= for a result with no row: the display data set has no row.;
%layout(
     data    = t_sev50
   , columns = t14_2_1_cols
   , var     = trt01a
   , file    = &spl_out./tlf/t_sev50
   , nodata  = No subject under 50 had a severe event
   , setup   = t_sev50_print
   , out     = t_sev50_display
 )
* Prints the setup of the empty table: the page has the text of nodata= in place of the rows.;
%print(&t_sev50_print.)

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=t14_2_1_display (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %layout above and run the program again. Its parameters:

   data          The stacked results (out= of %stack) (required)
   columns       The columns (out= of %columns): the place, the header and the N of each column
                 (required)
   var           The column variable of the results: the same variable as var= of %columns
                 (required)
   page          A group variable of the results, such as page = sex: one page per value, in the
                 order of its numeric twin (SEXN), else of its values. Its values are not rows of
                 the table; each page starts with its first block, and the header of a column on a
                 page has the N of that page. Give %columns the same page=. It goes into the setup.
                 (optional)
   format        The labels of categories: pairs of a variable and a character format, as in a
                 FORMAT statement (format = sex $sexf. race $racef.). A value that the format
                 decodes shows its label. (optional)
   label         Column labels for %print: name="text" pairs, separated by blanks. They go into the
                 setup after row=" ". (optional)
   rows          The rows of a page for %print (rows= of %print): a whole number. It goes into the
                 setup. (optional)
   file          The output of %print: a path without its extension (file= of %print). It goes into
                 the setup. (optional)
   nodata        The text that %print prints when there is no row (nodata= of %print): a text
                 without quotes, as in %print, where a quote in it is printed. It goes into the
                 setup. (optional)
   setup         The name of a global macro variable that keeps the %print call of out=: a SAS name
                 that does not start with SYS or SPL_. When not given, no setup is made. (optional)
   out           The name of the display data set (required)
   debug         yes: keep the work data sets _layout_* (default: no)
*/
