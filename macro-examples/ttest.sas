/* PROGRAM   ttest.sas
   book      Sapling SAS macros: play with %ttest
   purpose   Returns the difference of the means of each pair of groups, with its confidence limits
             and the t-test p-value. Use %wilcoxon when the values are not normal, %anova for one
             test of all the groups, and %lsmeans for a model with covariates. The macro writes a
             result: a data set with one row per number (the result shape, see %stack). The test is
             the two-sample t-test of PROC TTEST, run BY each pair, the group first. The statistics:
             - diff: the mean of the group minus the mean of the group it is compared with -
             diff_se: the standard error of diff - lcl, ucl: the confidence limits of diff - pval:
             the two-sided p-value, of Student's test with the pooled variance (variances=equal) or
             of Welch's test with Satterthwaite's degrees of freedom (variances=unequal) The macro
             uses one record per subject: when a subject has several records, the first one.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/ttest/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %ttest */
* Compares each pair of groups with the pooled t test: the difference, its SE, limits and p value.;
%ttest(
     data  = advs
   , where = (paramcd = 'SYSBP' AND avisit = 'Week 12' AND anl01fl = 'Y')
   , var   = chg
   , by    = trt01p
   , order = trt01pn
   , out   = sbp_t
 )
* Uses the Welch test of unequal variances on two pairs: the SE, limits and p value change.;
%ttest(
     data      = advs
   , where     = (paramcd = 'SYSBP' AND avisit = 'Week 12' AND anl01fl = 'Y')
   , var       = chg
   , by        = trt01p
   , pairs     = "Xanomeline High Dose" "Placebo"
               # "Xanomeline Low Dose"  "Placebo"
   , variances = unequal
   , out       = sbp_welch
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=sbp_t (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %ttest above and run the program again. Its parameters:

   data          The input data set: one record per subject, with USUBJID (required)
   where         The records to use: a condition in parentheses, such as where = (avisit = 'Week
                 24') (optional)
   var           The variable to compare: one numeric variable (required)
   by            The groups: one character variable (trt01a, not trt01an) (required)
   pairs         Which groups to compare. all: each later group against each earlier one, in the
                 order of order= (else of the values). Or the pairs, separated by #: in each pair
                 the group first, then the group it is compared with, each value in quotes (pairs =
                 "Drug" "Placebo" # "High" "Low") (default: all)
   order         The order of the groups: one numeric variable with one value per group (order =
                 trt01an) (optional)
   variances     equal (Student's test, the Pooled row of PROC TTEST) or unequal (Welch's test, the
                 Satterthwaite row) (default: equal)
   level         The confidence level: a number between 0 and 1 (level = 0.90) (default: 0.95)
   stats         The statistics, in the order of the rows: each name with its pattern of the printed
                 number, separated by blanks. The names are diff, diff_se, lcl, ucl and pval. A name
                 without a pattern takes its default pattern: see the table of default patterns (How
                 a number is kept and printed). (default: diff="XX.X" diff_se="XX.XX" lcl="XX.X"
                 ucl="XX.X" pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _ttest_* (default: no)
*/
