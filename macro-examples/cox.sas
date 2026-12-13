/* PROGRAM   cox.sas
   book      Sapling SAS macros: play with %cox
   purpose   Returns the hazard ratio of pairs of groups from a Cox proportional hazards model, with
             its confidence limits and p-value. Use %logrank for the test of all groups together
             without a model, and %interaction_phreg for the test of a treatment-by-subgroup
             interaction. The macro writes a result: a data set with one row per number (the result
             shape, see %stack). The model has the groups, the covariates and the class factors.
             With strata=, each combination of the values of the strata variables is a stratum with
             its own baseline hazard. All pairs come from one fit: hr is the hazard ratio, lcl and
             ucl are its Wald confidence limits, and pval is the Wald p-value of the pair. With
             pvalue=logrank, pval is the log-rank test of the two groups of the pair, in the same
             strata (PROC LIFETEST); the hazard ratio and its limits stay those of the model. The
             model uses one record per subject (in each group of within=). CNSR 0 is an event and
             any positive value is a censoring, as in ADaM, where the value names the reason of the
             censoring: a CNSR of 2 is censored as 1 is. A record used with a missing or negative
             CNSR stops the macro with an ERROR.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/cox/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte (their code is in _examples/)
   */
%INCLUDE "_examples/tte.sas";

/* the example of %cox */
* Gives the hazard ratio of each pair, stratified by sex, with its limits and p value.;
%cox(
     data   = adttde
   , var    = aval
   , by     = trt01a
   , strata = sex
   , order  = trt01an
   , out    = ttde_hr
 )
* Gives the hazard ratio against Placebo for each sex: the rows carry SEX, for a forest plot.;
%cox(
     data   = adttde
   , var    = aval
   , by     = trt01a
   , within = sex
   , pairs  = "Xanomeline High Dose" "Placebo"
            # "Xanomeline Low Dose"  "Placebo"
   , out    = hr_sex
 )
* Gives the hazard ratio against Placebo for each age group.;
%cox(
     data   = adttde
   , var    = aval
   , by     = trt01a
   , within = agegr1
   , pairs  = "Xanomeline High Dose" "Placebo"
            # "Xanomeline Low Dose"  "Placebo"
   , out    = hr_age
 )
* Uses the Breslow ties, and as p value the log rank test of the two groups of each pair.;
%cox(
     data   = adttde
   , var    = aval
   , by     = trt01a
   , pairs  = "Xanomeline High Dose" "Placebo"
            # "Xanomeline Low Dose"  "Placebo"
   , ties   = breslow
   , pvalue = logrank
   , out    = ttde_hr_lr
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ttde_hr (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %cox above and run the program again. Its parameters:

   data          The input data set: one record per subject, with USUBJID, the time and the
                 censoring variable (required)
   where         The records to use: a condition in parentheses, such as where = (paramcd = 'TTDE')
                 (optional)
   var           The time: one numeric variable, such as aval (required)
   by            The groups of the model: one character variable (required)
   cnsr          The censoring variable: one numeric variable, 0 for an event and a positive value
                 for a censoring (the ADaM CNSR: 1, 2 ... name the reason). A missing or negative
                 value on a record used stops the macro with an ERROR. (default: CNSR)
   within        One model in each group of these variables, separated by blanks (within = sex for
                 the levels of a subgroup). A record with a missing value of one of them is not
                 used. (optional)
   covars        The numeric covariates of the model, separated by blanks (covars = age) (optional)
   class         The class factors of the model, separated by blanks (class = sitegr1) (optional)
   strata        The strata of the model, separated by blanks (strata = sitegr1). When not given,
                 the model has no strata. (optional)
   pairs         The pairs of groups to compare. all: each later group against each earlier one, in
                 the order of order= (or of the values). Or a list of pairs separated by #: the
                 group first, then the group it is compared with, each value in quotes ("Drug"
                 "Placebo" # "High" "Low") (default: all)
   order         The order of the groups: one numeric variable with one value per group (order =
                 trt01pn) (optional)
   ties          The method for tied times: efron, breslow, or exact (TIES=DISCRETE of PROC PHREG,
                 which coxph of R calls exact). discrete is accepted as another name of exact
                 (default: efron)
   pvalue        The p-value of each pair: wald (the Wald test of the pair in the model) or logrank
                 (the log-rank test of the two groups of the pair, in the strata). logrank is not
                 possible with within= (default: wald)
   level         The confidence level: a number between 0 and 1 (default: 0.95)
   stats         The statistics, in the order of the rows: each name with its pattern of the printed
                 number, separated by blanks. The names are hr, lcl, ucl and pval. A name without a
                 pattern takes its default pattern: see the table of default patterns (How a number
                 is kept and printed). (default: hr="XX.XX" lcl="XX.XX" ucl="XX.XX" pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _cox_* (default: no)
*/
