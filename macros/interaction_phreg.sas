/* PROGRAM   interaction_phreg.sas
   book      Sapling SAS macros: play with %interaction_phreg
   purpose   Returns the p-value of the treatment-by-subgroup interaction in a Cox model of a time
             to an event. Use %interaction_glm for a continuous variable, %interaction_logistic for
             a response, and %interaction_genmod for a count with its exposure. The macro writes a
             result: a data set with one row per number (the result shape, see %stack). The macro
             fits two models with PROC PHREG, in the strata of strata=: the groups, the covariates,
             the class factors and the factor; and the same model with the treatment-by-factor
             terms. pval is the likelihood-ratio test: the difference of the likelihood-ratio
             chi-squares of the two fits (twice the difference of the log partial likelihoods), with
             the difference of their degrees of freedom. The models use one record per subject: a
             record with a missing time, group or level is not used. CNSR 0 is an event and any
             positive value is a censoring, as in ADaM, where the value names the reason of the
             censoring: a CNSR of 2 is censored as 1 is. A record used with a missing or negative
             CNSR stops the macro with an ERROR.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/interaction_phreg/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte (their code is in _examples/)
   */
%INCLUDE "_examples/tte.sas";

/* the example of %interaction_phreg */
* Tests the treatment by sex interaction of the time to the event in a Cox model.;
%interaction_phreg(
     data   = adttde
   , var    = aval
   , by     = trt01a
   , factor = sex
   , label  = "Sex"
   , out    = ttde_int
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ttde_int (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %interaction_phreg above and run the program again. Its parameters:

   data          The input data set: one record per subject, with USUBJID, the time and the
                 censoring variable (required)
   where         The records to use: a condition in parentheses, such as where = (ittfl = 'Y')
                 (optional)
   var           The time: one numeric variable, such as aval (required)
   by            The groups of the model, the treatment: one variable (required)
   factor        The factor of the subgroups: one variable whose values are its levels (factor =
                 sex) (required)
   cnsr          The censoring variable: one numeric variable, 0 for an event and a positive value
                 for a censoring (the ADaM CNSR: 1, 2 ... name the reason). A missing or negative
                 value on a record used stops the macro with an ERROR. (default: CNSR)
   covars        The numeric covariates of the model, separated by blanks (covars = base) (optional)
   class         The other class factors of the model, separated by blanks (class = sitegr1)
                 (optional)
   strata        The strata of the models, separated by blanks (strata = sitegr1). When not given,
                 the models have no strata. (optional)
   ties          The method for tied times: efron, breslow, or exact (TIES=DISCRETE of PROC PHREG).
                 discrete is accepted as another name of exact (default: efron)
   stats         The statistic with its pattern of the printed number: pval (default: pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _interaction_phreg_* (default: no)
*/
