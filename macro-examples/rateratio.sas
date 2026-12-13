/* PROGRAM   rateratio.sas
   book      Sapling SAS macros: play with %rateratio
   purpose   Returns the rate ratios of pairs of groups from a Poisson or negative binomial model,
             with confidence limits and p-values. Use %rate for the rate of each group without a
             model. The model is PROC GENMOD of a count with the logarithm of the exposure as the
             offset, on the groups, the covariates and the class factors, one record per subject
             (the first with a count). The dispersion k of a negative binomial model is estimated by
             maximum likelihood. All pairs come from one fit. The macro writes a result: a data set
             with one row per number (the result shape, see %stack).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/rateratio/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %rateratio */
* Compares the event counts in a negative binomial model: STAT irr is the rate ratio.;
%rateratio(
     data     = adsl
   , where    = (trtdurd > 0)
   , var      = teaecnt
   , by       = trt01a
   , exposure = trtdurd / 365.25
   , dist     = negbin
   , order    = trt01an
   , out      = ae_rr
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ae_rr (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %rateratio above and run the program again. Its parameters:

   data          The input data set, with USUBJID: one record per subject (required)
   where         The records to use: a condition in parentheses, such as where = (trtdurd > 0)
                 (optional)
   var           The count: one numeric variable (var = teaecnt) (required)
   by            The groups of the model: one character variable (required)
   exposure      The exposure of each subject: a numeric variable, or an expression of variables of
                 data=, such as exposure = trtdurd / 365.25 for years. A subject with an exposure of
                 0 or less is not used in the model. (required)
   within        One model in each group of these variables, separated by blanks, such as the levels
                 of a subgroup (within = sex) (optional)
   covars        The covariates: numeric variables separated by blanks (covars = age) (optional)
   class         The class factors besides the groups: variables separated by blanks (class = sex)
                 (optional)
   dist          The distribution of the count: poisson, or negbin (also nb) for the negative
                 binomial (default: poisson)
   pairs         The pairs of groups to compare. all: each later group against each earlier one, in
                 the order of order= (or of the values). Or the pairs separated by #, each the group
                 first and then the group it is compared with, a value with a blank or a hyphen in
                 quotes: pairs = "Drug" "Placebo" # "High" "Low" (default: all)
   order         The order of the groups: one numeric variable with one value per group (order =
                 trt01an) (optional)
   level         The confidence level of the limits: a number between 0 and 1 (default: 0.95)
   stats         The statistics, in the order of the rows: each name with the pattern of its printed
                 number, separated by blanks. The names are irr, lcl, ucl and pval. A name without a
                 pattern takes its default pattern: see the table of default patterns (How a number
                 is kept and printed). (default: irr="XX.XX" lcl="XX.XX" ucl="XX.XX" pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _rateratio_* (default: no)
*/
