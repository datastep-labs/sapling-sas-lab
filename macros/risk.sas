/* PROGRAM   risk.sas
   book      Sapling SAS macros: play with %risk
   purpose   Returns the risk difference, relative risk or odds ratio of pairs of groups, with its
             confidence interval and p-value. Use %logistic for an odds ratio adjusted for
             covariates in a model, and %fisher for only the p-value of an adverse event. For each
             pair the macro makes the 2 x 2 table of the two groups (the group first) by the event
             of event= against the rest, one record per subject, with PROC FREQ. measure= gives the
             estimate: - rd: the risk difference, with the interval of ci= - rr: the relative risk,
             with the Wald interval of its logarithm - or: the odds ratio, with the Wald interval of
             its logarithm The p-value is that of Pearson's chi-square test without continuity
             correction. With strata= the macro gives the Mantel-Haenszel risk difference
             (COMMONRISKDIFF, CL=MH) and the p-value of the CMH test. The macro writes a result: a
             data set with one row per number (the result shape, see %stack).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/risk/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %termflags (their code is in
   _examples/) */
%INCLUDE "_examples/termflags.sas";

/* the example of %risk */
* Gives the risk difference of discontinuation of each pair, its Newcombe limits and p value.;
%risk(
     data  = adsl
   , var   = eosstt
   , event = "DISCONTINUED"
   , by    = trt01a
   , order = trt01an
   , ci    = newcombe
   , out   = eos_rd
 )
* Gives the risk difference of each flagged term against Placebo, within its class and term.;
%risk(
     data   = work.ae_flags
   , var    = flag
   , event  = "Y"
   , by     = trt01a
   , within = aebodsys aedecod
   , pairs  = "Xanomeline High Dose" "Placebo"
            # "Xanomeline Low Dose"  "Placebo"
   , ci     = newcombe
   , out    = ae_rd
 )
* Asks for the relative risk with measure=rr: the rows of STAT rr hold the ratio of the two risks.;
%risk(
     data    = adsl
   , var     = eosstt
   , event   = "DISCONTINUED"
   , by      = trt01a
   , order   = trt01an
   , measure = rr
   , out     = eos_rr
 )
* Stratifies by sex: the risk difference is the Mantel Haenszel estimate over the strata.;
%risk(
     data   = adsl
   , var    = eosstt
   , event  = "DISCONTINUED"
   , by     = trt01a
   , strata = sex
   , order  = trt01an
   , out    = eos_rd_mh
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=eos_rd (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %risk above and run the program again. Its parameters:

   data          The input data set, with USUBJID: one record per subject, or per subject and term
                 with within= (required)
   where         The records to use: a condition in parentheses, such as where = (saffl = 'Y')
                 (optional)
   var           The response: one variable with two values, numeric or character (required)
   event         The value of var= that is the event, in quotes (event = "DISCONTINUED") (default:
                 "Y")
   by            The groups: one character variable (required)
   within        One comparison in each group of these variables, separated by blanks, such as each
                 term of an adverse event table with the flags of %termflags (within = aebodsys
                 aedecod) (optional)
   strata        The strata of the Mantel-Haenszel risk difference: variables separated by blanks.
                 Only with measure=rd. (optional)
   pairs         The pairs of groups to compare. all: each later group against each earlier one, in
                 the order of order= (or of the values). Or the pairs separated by #, each the group
                 first and then the group it is compared with, a value with a blank or a hyphen in
                 quotes: pairs = "Drug" "Placebo" # "High" "Low" (default: all)
   order         The order of the groups: one numeric variable with one value per group (order =
                 trt01an) (optional)
   measure       The estimate of the group against the group it is compared with: rd, the risk
                 difference, a difference of two proportions between -1 and 1 (0.25 is 25 percentage
                 points), not of percents; rr, the relative risk, the ratio of the two risks; or or,
                 the odds ratio, the ratio of the two odds. A ratio has no unit. (default: rd)
   ci            The interval of a risk difference: wald, the Wald interval (CL=WALD); newcombe, the
                 hybrid score interval of Newcombe, from the Wilson interval of each risk
                 (CL=NEWCOMBE); mn or miettinen-nurminen, the score interval of Miettinen and
                 Nurminen (CL=MN); ac or agresti-caffo, the interval of Agresti and Caffo, a Wald
                 interval with one event and one non-event added to each group (CL=AC); or mh, the
                 interval of Mantel and Haenszel, which needs strata=. With strata= the interval is
                 always mh, whatever ci= says. (default: wald)
   level         The confidence level of the interval: a number between 0 and 1 (default: 0.95)
   stats         The statistics, in the order of the rows: each name with the pattern of its printed
                 number, separated by blanks. When not given: rd="X.XXX" lcl="X.XXX" ucl="X.XXX"
                 pval="X.XXX"; for measure=rr or or, rr="XX.XX" or or="XX.XX" with lcl="XX.XX"
                 ucl="XX.XX" pval="X.XXX". A name without a pattern takes its default pattern: see
                 the table of default patterns (How a number is kept and printed). (optional)
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _risk_* (default: no)
*/
