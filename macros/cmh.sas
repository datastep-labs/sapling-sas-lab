/* PROGRAM   cmh.sas
   book      Sapling SAS macros: play with %cmh
   purpose   Returns the p-value of the Cochran-Mantel-Haenszel test of the groups against the
             categories of a response, within strata. Use %chisq for the same test without strata.
             Each subject counts once in each group, category and stratum. A record with a missing
             group, category or value of within= is not used. statistic= chooses the test: -
             general: the test of general association - rowmean: the test that the mean scores of
             the groups differ; the scores are the values of the numeric response (SCORES=TABLE) The
             macro writes a result: a data set with one row per number (the result shape, see
             %stack).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/cmh/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %cmh */
* Tests the status at the end of the study across the groups, stratified by sex: one p value.;
%cmh(
     data   = adsl
   , var    = eosstt
   , by     = trt01a
   , strata = sex
   , label  = "Discontinued the study"
   , out    = eos_cmh
 )
* Uses the row mean score statistic for the ordered age groups: one p value.;
%cmh(
     data      = adsl
   , var       = agegr1
   , by        = trt01a
   , statistic = rowmean
   , label     = "Age group"
   , out       = agegr_cmh
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=eos_cmh (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %cmh above and run the program again. Its parameters:

   data          The input data set: the records, with USUBJID (required)
   where         The records to use: a condition in parentheses, such as where = (avisit = 'Week
                 24') (optional)
   var           The categories of the response: one variable; numeric for statistic=rowmean
                 (required)
   by            The groups to compare: one variable (required)
   strata        The stratification variables, separated by blanks (strata = sitegr1). When not
                 given, the test has one stratum. (optional)
   within        One test in each group of these variables, separated by blanks, such as a parameter
                 and a visit (within = paramcd avisit) (optional)
   statistic     The test: general (general association) or rowmean (the mean scores of the groups
                 differ) (default: general)
   stats         The statistic pval and the pattern of its printed number, such as stats =
                 pval="X.XXXX" (default: pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _cmh_* (default: no)
*/
