/* PROGRAM   chisq.sas
   book      Sapling SAS macros: play with %chisq
   purpose   Returns the p-value of the Pearson chi-square test of the groups against the categories
             of a response. Use %fisher for subjects with a record against subjects without (an
             adverse event), and %cmh for a test within strata. The test has no continuity
             correction. Each subject counts once in each group and category. A record with a
             missing group, category or value of within= is not used. With exact=yes the macro gives
             Fisher's exact test of the same table. The macro writes a result: a data set with one
             row per number (the result shape, see %stack).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/chisq/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %chisq */
* Tests sex across the groups: one row, the p value of the chi square test.;
%chisq(
     data  = adsl
   , var   = sex
   , by    = trt01a
   , label = "Sex"
   , out   = sex_chisq
 )
* Runs the exact test of the normal range within each parameter: one p value per parameter.;
%chisq(
     data   = adlb
   , where  = (avisit = 'Week 24')
   , var    = anrind
   , by     = trt01a
   , within = paramcd
   , exact  = yes
   , out    = nr_test
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=sex_chisq (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %chisq above and run the program again. Its parameters:

   data          The input data set: the records, with USUBJID (required)
   where         The records to use: a condition in parentheses, such as where = (avisit = 'Week
                 24') (optional)
   var           The categories of the response: one variable, numeric or character (required)
   by            The groups to compare: one variable (required)
   within        One test in each group of these variables, separated by blanks, such as a parameter
                 and a visit (within = paramcd avisit) (optional)
   exact         yes: Fisher's exact test of the same table instead of the chi-square test (default:
                 no)
   stats         The statistic pval and the pattern of its printed number, such as stats =
                 pval="X.XXXX" (default: pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _chisq_* (default: no)
*/
