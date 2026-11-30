/* PROGRAM   interaction_genmod.sas
   book      Sapling SAS macros: play with %interaction_genmod
   purpose   Returns the p-value of the treatment-by-subgroup interaction in a Poisson or negative
             binomial model of a count. Use %interaction_glm for a continuous variable,
             %interaction_logistic for a response, and %interaction_phreg for a time to an event.
             The macro writes a result: a data set with one row per number (the result shape, see
             %stack). The macro fits two models with PROC GENMOD, with the logarithm of the exposure
             as the offset: the groups, the covariates, the class factors and the factor; and the
             same model with the treatment-by-factor terms. In a negative binomial model, each fit
             estimates its own dispersion k. pval is the likelihood-ratio test: twice the difference
             of the full log likelihoods of the two fits, with the difference of the numbers of
             their estimated coefficients. The models use one record per subject: a record with a
             missing count, group or level is not used.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/interaction_genmod/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %interaction_genmod */
* Tests the treatment by sex interaction of the event counts in a negative binomial model.;
%interaction_genmod(
     data     = adsl
   , where    = (trtdurd > 0)
   , var      = teaecnt
   , by       = trt01a
   , factor   = sex
   , exposure = trtdurd / 365.25
   , dist     = negbin
   , label    = "Sex"
   , out      = ae_int
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ae_int (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %interaction_genmod above and run the program again. Its parameters:

   data          The input data set: one record per subject, with USUBJID (required)
   where         The records to use: a condition in parentheses, such as where = (ittfl = 'Y')
                 (optional)
   var           The count: one numeric variable, such as the number of events of each subject
                 (required)
   by            The groups of the model, the treatment: one variable (required)
   factor        The factor of the subgroups: one variable whose values are its levels (factor =
                 sex) (required)
   exposure      The exposure of each subject: a numeric variable, or an expression of it (exposure
                 = trtdurd / 365.25). It must be above 0, because the offset is its logarithm.
                 (required)
   covars        The numeric covariates of the model, separated by blanks (covars = base) (optional)
   class         The other class factors of the model, separated by blanks (class = sitegr1)
                 (optional)
   dist          The distribution of the count: poisson or negbin (nb is accepted as another name of
                 negbin) (default: poisson)
   stats         The statistic with its pattern of the printed number: pval (default: pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _interaction_genmod_* (default: no)
*/
