/* PROGRAM   lsmeans.sas
   book      Sapling SAS macros: play with %lsmeans
   purpose   The ANCOVA of the groups: returns the differences of the LS means of pairs of groups in
             a linear model, with confidence limits and p-values. Use %ancova for the test of one
             numeric term (a dose response), and %mmrm for repeated visits of a subject. The model
             is PROC MIXED without a random effect (least squares): the covariates, the class
             factors and the groups, one record per subject (the first with a value; when where=
             leaves a second record of a subject, the log has a NOTE with their number). Give a
             where= that leaves one record per subject, such as one parameter at one visit with
             anl01fl = 'Y'; otherwise each subject has the first of its records in the order of
             data=, whichever it is. The LS mean of each group comes when stats= asks for it. The
             macro writes a result: a data set with one row per number (the result shape, see
             %stack).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/lsmeans/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %lsmeans */
* Gives the difference of the LS means of every pair at Week 12, adjusted for baseline and sex.;
%lsmeans(
     data   = advs
   , where  = (paramcd = 'SYSBP' AND avisit = 'Week 12' AND anl01fl = 'Y')
   , var    = chg
   , by     = trt01p
   , covars = base
   , class  = sex
   , pairs  = all
   , order  = trt01pn
   , out    = sbp_ls
 )
* Without class=sex, two pairs at a 90 percent level: High Dose -5.73 here, not -5.24 as above.;
%lsmeans(
     data   = advs
   , where  = (paramcd = 'SYSBP' AND avisit = 'Week 12' AND anl01fl = 'Y')
   , var    = chg
   , by     = trt01p
   , covars = base
   , pairs  = "Xanomeline High Dose" "Placebo"
            # "Xanomeline Low Dose"  "Placebo"
   , order  = trt01pn
   , level  = 0.90
   , stats  = lsmean lsmean_se diff lcl ucl pval
   , out    = sbp_ls90
 )
* Fits one model at each visit with within=avisit: High Dose against Placebo at Week 12 and 24.;
%lsmeans(
     data   = advs
   , where  = (paramcd = 'SYSBP' AND avisit IN ('Week 12' 'Week 24') AND anl01fl = 'Y')
   , var    = chg
   , by     = trt01p
   , within = avisit
   , covars = base
   , class  = sex
   , pairs  = "Xanomeline High Dose" "Placebo"
   , order  = trt01pn
   , out    = sbp_ls_vis
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=sbp_ls (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %lsmeans above and run the program again. Its parameters:

   data          The input data set, with USUBJID (required)
   where         The records to use: a condition in parentheses, such as where = (paramcd = 'SYSBP'
                 AND avisit = 'Week 12') (optional)
   var           The response: one numeric variable (required)
   by            The groups of the model: one character variable (required)
   within        One model in each group of these variables, separated by blanks (within = paramcd)
                 (optional)
   covars        The covariates: numeric variables separated by blanks (covars = base) (optional)
   class         The class factors besides the groups: variables separated by blanks (class = sex)
                 (optional)
   pairs         The pairs of groups to compare. all: each later group against each earlier one, in
                 the order of order= (or of the values). Or the pairs separated by #, each the group
                 first and then the group it is compared with, a value with a blank or a hyphen in
                 quotes: pairs = "Drug" "Placebo" # "High" "Low" (default: all)
   order         The order of the groups: one numeric variable with one value per group (order =
                 trt01pn) (optional)
   level         The confidence level of the limits: a number between 0 and 1 (default: 0.95)
   stats         The statistics, in the order of the rows: each name with the pattern of its printed
                 number, separated by blanks. The names are diff, diff_se, lcl, ucl, pval, lsmean,
                 lsmean_se, lsmean_lcl and lsmean_ucl. A name without a pattern takes its default
                 pattern: see the table of default patterns (How a number is kept and printed).
                 (default: diff="XX.X" diff_se="XX.XX" lcl="XX.X" ucl="XX.X" pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _lsmeans_* (default: no)
*/
