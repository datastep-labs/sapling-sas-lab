/* PROGRAM   columns.sas
   book      Sapling SAS macros: play with %columns
   purpose   Returns the columns of a table: one row per column, with its N and the header that
             shows the N. A header is the value, a | and the N: Placebo|(N=86). %layout reads it to
             place each number and to label each column; the N comes from the population of n=, not
             from the counts of %freq. - The columns are the values of the column variable in the
             results and in the population. - They are in the order of the numeric twin of order=,
             else of their values; the Total is last. - The N of a column is the number of subjects
             of n= with its value; the N of the Total is all subjects of n=. - Without n= the
             columns have no N, and the header is the value alone. - With page= each page has the
             same columns, and the N of a column is the N of its page: with page = sex on the
             example data, Placebo|(N=33) on the page of the males and Placebo|(N=53) on the page of
             the females.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/columns/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas";

/* the example of %columns */
* Makes the four columns with their N from adsl, the Total last, in the order of TRT01AN.;
%columns(
     data  = t14_2_1
   , n     = adsl
   , var   = trt01a
   , order = trt01an
   , total = yes
   , out   = t14_2_1_cols
 )
* Gives page=sex: one row per column and sex, the N of each column on the page of its sex.;
%columns(
     data  = t14_1_1
   , n     = adsl
   , var   = trt01a
   , order = trt01an
   , page  = sex
   , total = yes
   , out   = t14_1_1_cols
 )
* Leaves out n=: the columns have no N and come in the order of their values, the Total last.;
%columns(
     data  = t14_2_1
   , var   = trt01a
   , total = yes
   , out   = t14_2_1_cols_no_n
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=t14_2_1_cols (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %columns above and run the program again. Its parameters:

   data          The stacked results (out= of %stack) (required)
   n             The population: a data set with USUBJID and the column variable, such as adsl. Each
                 subject counts once in the N of its column. When not given, the columns have no N.
                 (optional)
   var           The column variable: one variable, the first variable of by= of the statistics
                 macros (var = trt01a) (required)
   order         The numeric twin of var= in n=, such as order = trt01an: the columns are in its
                 order. When not given, the columns are in the order of their values. (optional)
   page          A variable of the results and of n=, such as page = sex: one page per value. The N
                 of a column is then the N of its page. Give %layout the same page=. (optional)
   total         yes: the results have the group Total (total = yes of the statistics macros); it is
                 the last column, and its N is all subjects of n=. A text in quotes is the other
                 name that the statistics macros gave the Total. (default: no)
   out           The name of the data set of the columns (required)
   debug         yes: keep the work data sets _columns_* (default: no)
*/
