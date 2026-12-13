/* PROGRAM   wilcoxon.sas
   book      Sapling SAS macros: play with %wilcoxon
   purpose   Returns the p-value of the Wilcoxon rank-sum test of each pair of groups, with the
             Hodges-Lehmann shift and its limits. Use %ttest when the values are normal and the
             difference of the means is wanted. The macro writes a result: a data set with one row
             per number (the result shape, see %stack). The test runs in PROC NPAR1WAY, BY each
             pair, the group first. The statistics: - pval: the two-sided p-value of the normal
             approximation, with the continuity correction when correction=yes (CORRECT=) -
             estimate: the Hodges-Lehmann estimate of the shift, the group minus the group it is
             compared with (HL) - lcl, ucl: the asymptotic (Moses) confidence limits of the shift
             The macro uses one record per subject: when a subject has several records, the first
             one.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/wilcoxon/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %wilcoxon */
* Compares each pair with the Wilcoxon rank sum test and the Hodges Lehmann estimate.;
%wilcoxon(
     data  = advs
   , where = (paramcd = 'DIABP' AND avisit = 'Week 12' AND anl01fl = 'Y')
   , var   = chg
   , by    = trt01p
   , order = trt01pn
   , out   = dbp_w
 )
* Leaves out the continuity correction for one pair: only the p value changes.;
%wilcoxon(
     data       = advs
   , where      = (paramcd = 'DIABP' AND avisit = 'Week 12' AND anl01fl = 'Y')
   , var        = chg
   , by         = trt01p
   , pairs      = "Xanomeline High Dose" "Placebo"
   , correction = no
   , out        = dbp_w_nocc
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=dbp_w (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %wilcoxon above and run the program again. Its parameters:

   data          The input data set: one record per subject, with USUBJID (required)
   where         The records to use: a condition in parentheses, such as where = (avisit = 'Week
                 24') (optional)
   var           The variable to compare: one numeric variable (required)
   by            The groups: one character variable (trt01a, not trt01an) (required)
   pairs         Which groups to compare. all: each later group against each earlier one, in the
                 order of order= (else of the values). Or the pairs, separated by #: in each pair
                 the group first, then the group it is compared with, each value in quotes (pairs =
                 "Drug" "Placebo" # "High" "Low") (default: all)
   order         The order of the groups: one numeric variable with one value per group (order =
                 trt01an) (optional)
   correction    yes: the continuity correction of the normal approximation; no: none (default: yes)
   level         The confidence level: a number between 0 and 1 (level = 0.90) (default: 0.95)
   stats         The statistics, in the order of the rows: each name with its pattern of the printed
                 number, separated by blanks. The names are estimate, lcl, ucl and pval. A name
                 without a pattern takes its default pattern: see the table of default patterns (How
                 a number is kept and printed). (default: estimate="XX.XX" lcl="XX.XX" ucl="XX.XX"
                 pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _wilcoxon_* (default: no)
*/
