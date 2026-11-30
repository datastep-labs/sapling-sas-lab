/* PROGRAM   interaction_glm.sas
   book      Sapling SAS macros: play with %interaction_glm
   purpose   Returns the p-value of the treatment-by-subgroup interaction in a linear model of a
             continuous variable. Use %interaction_logistic for a response, %interaction_genmod for
             a count with its exposure, and %interaction_phreg for a time to an event. The macro
             writes a result: a data set with one row per number (the result shape, see %stack). The
             model has the groups, the covariates, the class factors, the factor and the
             treatment-by-factor terms. pval is the Type III F test of the treatment-by-factor terms
             (PROC GLM). For this term of the highest order, the test is the same as the F test of
             the model with the terms against the model without them. The model uses one record per
             subject: a record with a missing value, group or level is not used.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/interaction_glm/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %interaction_glm */
* Tests the treatment by sex interaction of the change at Week 12, adjusted for baseline.;
%interaction_glm(
     data   = advs
   , where  = (paramcd = 'SYSBP' AND avisit = 'Week 12' AND anl01fl = 'Y')
   , var    = chg
   , by     = trt01p
   , factor = sex
   , covars = base
   , label  = "Sex"
   , out    = sbp_int
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=sbp_int (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %interaction_glm above and run the program again. Its parameters:

   data          The input data set: one record per subject, with USUBJID (required)
   where         The records to use: a condition in parentheses, such as where = (ittfl = 'Y')
                 (optional)
   var           The variable of the model: one numeric variable, such as chg (required)
   by            The groups of the model, the treatment: one variable (required)
   factor        The factor of the subgroups: one variable whose values are its levels (factor =
                 sex) (required)
   covars        The numeric covariates of the model, separated by blanks (covars = base) (optional)
   class         The other class factors of the model, separated by blanks (class = sitegr1)
                 (optional)
   stats         The statistic with its pattern of the printed number: pval (default: pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _interaction_glm_* (default: no)
*/
