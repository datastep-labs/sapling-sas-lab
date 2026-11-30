/* PROGRAM   logrank.sas
   book      Sapling SAS macros: play with %logrank
   purpose   Returns the p-value of the log-rank test that compares the time to an event between the
             groups. Use %km for the medians of the groups, and %cox for a hazard ratio with its
             confidence interval. The macro writes a result: a data set with one row per number (the
             result shape, see %stack). The test uses one record per subject: when a subject has
             several records, the first one in the order of USUBJID is used, so where= must select
             one parameter. With strata=, the test is the stratified log-rank test: each combination
             of the values of the strata variables is one stratum (STRATA strata / GROUP=by of PROC
             LIFETEST). With only one group there is no test, and the p-value is missing. CNSR 0 is
             an event and any positive value is a censoring, as in ADaM, where the value names the
             reason of the censoring: a CNSR of 2 is censored as 1 is. A record used with a missing
             or negative CNSR stops the macro with an ERROR.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/logrank/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte (their code is in _examples/)
   */
%INCLUDE "_examples/tte.sas";

/* the example of %logrank */
* Tests the curves of the groups with the log rank test, stratified by sex: one p value.;
%logrank(
     data   = adttde
   , var    = aval
   , by     = trt01a
   , strata = sex
   , out    = ttde_test
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ttde_test (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %logrank above and run the program again. Its parameters:

   data          The input data set: one record per subject, with USUBJID, the time and the
                 censoring variable (required)
   where         The records to use: a condition in parentheses, such as where = (paramcd = 'TTDE')
                 (optional)
   var           The time: one numeric variable, such as aval (required)
   by            The groups to compare: one variable (required)
   cnsr          The censoring variable: one numeric variable, 0 for an event and a positive value
                 for a censoring (the ADaM CNSR: 1, 2 ... name the reason). A missing or negative
                 value on a record used stops the macro with an ERROR. (default: CNSR)
   strata        The strata of a stratified test: one variable or several, separated by blanks
                 (strata = sitegr1). When not given, the test is not stratified. (optional)
   stats         The statistic with its pattern of the printed number: pval (default: pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _logrank_* (default: no)
*/
