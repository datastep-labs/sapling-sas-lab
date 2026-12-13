/* PROGRAM   adjust.sas
   book      Sapling SAS macros: play with %adjust
   purpose   Adds the adjusted p-values of a family of pairs of groups to a result: one row padj per
             pair. Use it after %lsmeans, %mmrm, %cox, %logistic, %risk, %rateratio, %ttest or
             %wilcoxon: it reads their rows with STAT pval. The family is the hypotheses of one
             multiplicity block: the pairs of family=, in their order. method= gives the adjustment:
             - bonferroni: Bonferroni (PROC MULTTEST); with weights=, the weighted Bonferroni test
             in a DATA step (the p-value divided by its weight, at most 1) - holm: Holm, the
             step-down Bonferroni test (PROC MULTTEST STEPBON) - hochberg: Hochberg (PROC MULTTEST)
             - hierarchy: the fixed sequence in a DATA step; each adjusted p-value is the largest
             p-value of its hypothesis and of the hypotheses before it Every row of data= with STAT
             pval and a pair of family= is one hypothesis of the family. When data= has a pair in
             several rows (the terms, visits or subgroups of within=), all of them are adjusted
             together, as one family. For a family in each term, call %adjust once per term, on a
             data set with only the rows of that term (a DATA step with WHERE first).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/adjust/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %lsmeans (their code is in
   _examples/) */
%INCLUDE "_examples/lsmeans.sas";

/* the example of %adjust */
* Adjusts the p values of the two comparisons against Placebo by Hochberg: PADJ after PVAL.;
%adjust(
     data   = sbp_ls
   , by     = trt01p
   , family = "Xanomeline High Dose" "Placebo"
            # "Xanomeline Low Dose"  "Placebo"
   , method = hochberg
   , out    = sbp_adj
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=sbp_adj (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %adjust above and run the program again. Its parameters:

   data          A result of pairs with the variables of by=, VERSUS, STAT and VALUE: the out= of
                 %lsmeans, %mmrm, %cox and the other macros of pairs (required)
   by            The groups: the variable of data= with the group of each pair (by = trt01p)
                 (required)
   family        The pairs of the family in their order, separated by #: each the group first and
                 then the group it is compared with, each value in quotes: family = "High" "Placebo"
                 # "Low" "Placebo". A pair is in the direction of the rows of data= (the group in
                 by=, then VERSUS): "Placebo" "High" does not find the row of High against Placebo.
                 (required)
   method        The adjustment: bonferroni, holm, hochberg or hierarchy (required)
   weights       The weights of a weighted Bonferroni test: one number per pair, in the order of
                 family=, separated by blanks (weights = 0.8 0.2). Only with method=bonferroni.
                 (optional)
   pattern       The pattern of the printed adjusted p-value, in quotes (default: "X.XXX")
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _adjust_* (default: no)
*/
