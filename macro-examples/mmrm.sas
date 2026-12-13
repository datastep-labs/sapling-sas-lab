/* PROGRAM   mmrm.sas
   book      Sapling SAS macros: play with %mmrm
   purpose   Returns the differences of the LS means of pairs of groups at one visit from a repeated
             measures mixed model. Use %lsmeans for one record per subject, and %ancova for the test
             of one numeric term. The model is PROC MIXED with a REPEATED statement: one record per
             subject and visit (the first with a value). When the covariance structure of type= does
             not converge, the macro tries the structures of fallback= in their order. The log names
             the structure used, in a NOTE such as "[mmrm] The covariance structure TYPE=un
             converged." (a structure that did not converge has its own NOTE, and the WARNING lines
             of PROC MIXED of that fit are not used). The macro adds visit= to the class factors:
             class= needs only the others. The LS mean of each group at the visit comes when stats=
             asks for it. The macro writes a result: a data set with one row per number (the result
             shape, see %stack).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/mmrm/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %mmrm */
* Fits the MMRM of the change at five visits and compares the groups at Week 24.;
%mmrm(
     data     = advs
   , where    = (paramcd = 'SYSBP' AND anl01fl = 'Y' AND avisitn IN (4 8 12 16 24))
   , var      = chg
   , by       = trt01p
   , visit    = avisit
   , at       = "Week 24"
   , model    = base trt01p avisit trt01p*avisit base*avisit
   , type     = un
   , fallback = toep
   , pairs    = all
   , order    = trt01pn
   , out      = sbp_mmrm
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=sbp_mmrm (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %mmrm above and run the program again. Its parameters:

   data          The input data set: one record per subject and visit (required)
   where         The records to use: a condition in parentheses, such as where = (paramcd = 'SYSBP'
                 AND anl01fl = 'Y') (optional)
   var           The response: one numeric variable (required)
   by            The groups: one character variable (required)
   visit         The visit: one variable, the repeated factor of the REPEATED statement. The macro
                 adds it to the class factors. (required)
   at            The visit of the LS means and their differences: a value of visit= in quotes (at =
                 "Week 24") (required)
   class         The class factors besides the groups and the subject: variables separated by blanks
                 (optional)
   subject       The subject: one variable (default: USUBJID)
   model         The fixed effects: the MODEL statement after the equal sign. It must have the term
                 of the groups by visit: model = base trt01p avisit trt01p*avisit. (required)
   type          The covariance structure: TYPE= of REPEATED (un, cs, ar(1), toep ...) (default: un)
   fallback      Other covariance structures to try in their order when one does not converge,
                 separated by blanks (fallback = toep cs) (optional)
   ddfm          The degrees of freedom: DDFM= of MODEL (bw is between-within, kr is Kenward-Roger)
                 (default: bw)
   method        The estimation method: reml or ml (default: reml)
   pairs         The pairs of groups to compare. all: each later group against each earlier one, in
                 the order of order= (or of the values). Or the pairs separated by #, each the group
                 first and then the group it is compared with, a value with a blank or a hyphen in
                 quotes: pairs = "Drug" "Placebo" # "High" "Low" (default: all)
   order         The order of the groups: one numeric variable with one value per group (order =
                 trt01pn) (optional)
   level         The confidence level of the limits: a number between 0 and 1 (default: 0.95)
   stats         The statistics, in the order of the rows: each name with the pattern of its printed
                 number, separated by blanks. The names are diff, diff_se, lcl, ucl, pval, lsmean
                 and lsmean_se. A name without a pattern takes its default pattern: see the table of
                 default patterns (How a number is kept and printed). (default: diff="XX.X"
                 diff_se="XX.XX" lcl="XX.X" ucl="XX.X" pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _mmrm_* (default: no)
*/
