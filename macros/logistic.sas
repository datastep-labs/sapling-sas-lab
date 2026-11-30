/* PROGRAM   logistic.sas
   book      Sapling SAS macros: play with %logistic
   purpose   Returns the odds ratios of pairs of groups from a logistic regression, with their Wald
             confidence limits and p-values. Use %risk for a risk difference, relative risk or odds
             ratio from the 2 x 2 table of a pair, without a model. The model is PROC LOGISTIC of a
             response with two values: the probability of the event of event= on the groups, the
             class factors and the covariates, one record per subject (the first with a response).
             All pairs come from one fit. The macro writes a result: a data set with one row per
             number (the result shape, see %stack).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/logistic/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %logistic */
* Gives the odds ratio of discontinuation for each pair, adjusted for age and sex.;
%logistic(
     data   = adsl
   , var    = eosstt
   , event  = "DISCONTINUED"
   , by     = trt01a
   , covars = age
   , class  = sex
   , order  = trt01an
   , out    = eos_or
 )
* Gives the odds ratio against Placebo for each sex: the rows carry SEX.;
%logistic(
     data   = adsl
   , var    = eosstt
   , event  = "DISCONTINUED"
   , by     = trt01a
   , within = sex
   , pairs  = "Xanomeline High Dose" "Placebo"
            # "Xanomeline Low Dose"  "Placebo"
   , out    = eos_or_sex
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=eos_or (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %logistic above and run the program again. Its parameters:

   data          The input data set, with USUBJID (required)
   where         The records to use: a condition in parentheses, such as where = (paramcd = 'RESP')
                 (optional)
   var           The response: one variable with two values, numeric or character (required)
   event         The value of var= that is the event, in quotes; for a number also in quotes (event
                 = "1"). PROC LOGISTIC alone models the first value in sort order. (default: "Y")
   by            The groups of the model: one character variable (required)
   within        One model in each group of these variables, separated by blanks, such as the levels
                 of a subgroup (within = sex) (optional)
   covars        The covariates: numeric variables separated by blanks (covars = age) (optional)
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
                 number, separated by blanks. The names are or, lcl, ucl and pval. A name without a
                 pattern takes its default pattern: see the table of default patterns (How a number
                 is kept and printed). (default: or="XX.XX" lcl="XX.XX" ucl="XX.XX" pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _logistic_* (default: no)
*/
