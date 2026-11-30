/* PROGRAM   ancova.sas
   book      Sapling SAS macros: play with %ancova
   purpose   Returns the Type III p-value of one numeric term in a linear model, such as the test of
             a dose response (test = trt01pn): the test of one numeric term, not a comparison of the
             groups. For the ANCOVA comparison of the groups, use %lsmeans; for a model of repeated
             visits, %mmrm. The model is PROC GLM: the class factors, the covariates and the tested
             term, one record per subject (the first with a value; when where= leaves a second
             record of a subject, the log has a NOTE with their number). Give a where= that leaves
             one record per subject, such as one parameter at one visit with anl01fl = 'Y';
             otherwise each subject has the first of its records in the order of data=, whichever it
             is. The coefficient of the term, its standard error and its confidence limits come when
             stats= asks for them. The macro writes a result: a data set with one row per number
             (the result shape, see %stack).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/ancova/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %ancova */
* Tests a linear dose response of the change at Week 12, adjusted for baseline: one p value.;
%ancova(
     data   = advs
   , where  = (paramcd = 'SYSBP' AND avisit = 'Week 12' AND anl01fl = 'Y')
   , var    = chg
   , covars = base
   , test   = trt01pn
   , label  = "Dose response"
   , out    = sbp_dose
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=sbp_dose (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %ancova above and run the program again. Its parameters:

   data          The input data set, with USUBJID (required)
   where         The records to use: a condition in parentheses, such as where = (paramcd = 'SYSBP'
                 AND avisit = 'Week 12') (optional)
   var           The response: one numeric variable (required)
   covars        The covariates: numeric variables separated by blanks (covars = base) (optional)
   class         The class factors: variables separated by blanks (class = sex) (optional)
   test          The tested term: one numeric variable, such as a dose or the number of a treatment
                 (test = trt01pn) (required)
   level         The confidence level of the limits: a number between 0 and 1 (default: 0.95)
   stats         The statistics, in the order of the rows: each name with the pattern of its printed
                 number, separated by blanks. The names are pval, estimate, se, lcl and ucl. A name
                 without a pattern takes its default pattern: see the table of default patterns (How
                 a number is kept and printed). (default: pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _ancova_* (default: no)
*/
