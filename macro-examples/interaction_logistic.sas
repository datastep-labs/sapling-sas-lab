/* PROGRAM   interaction_logistic.sas
   book      Sapling SAS macros: play with %interaction_logistic
   purpose   Returns the p-value of the treatment-by-subgroup interaction in a logistic regression
             of a response. Use %interaction_glm for a continuous variable, %interaction_genmod for
             a count with its exposure, and %interaction_phreg for a time to an event. The macro
             writes a result: a data set with one row per number (the result shape, see %stack). The
             macro fits two models with PROC LOGISTIC: the groups, the covariates, the class factors
             and the factor; and the same model with the treatment-by-factor terms. pval is the
             likelihood-ratio test: the difference of the likelihood-ratio chi-squares of the two
             fits, with the difference of their degrees of freedom. The models use one record per
             subject: a record with a missing response, group or level is not used.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/interaction_logistic/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %interaction_logistic */
* Tests the treatment by sex interaction of discontinuation in a logistic model with age.;
%interaction_logistic(
     data   = adsl
   , var    = eosstt
   , event  = "DISCONTINUED"
   , by     = trt01a
   , factor = sex
   , covars = age
   , label  = "Sex"
   , out    = eos_int
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=eos_int (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %interaction_logistic above and run the program again. Its parameters:

   data          The input data set: one record per subject, with USUBJID (required)
   where         The records to use: a condition in parentheses, such as where = (ittfl = 'Y')
                 (optional)
   var           The response: one variable, such as avalc (required)
   event         The value of the response that is the event: a text in quotes ("Y") (default: "Y")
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
   debug         yes: keep the work data sets _interaction_logistic_* (default: no)
*/
