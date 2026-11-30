/* PROGRAM   fisher.sas
   book      Sapling SAS macros: play with %fisher
   purpose   Returns the p-value of Fisher's exact test of the subjects with a record against the
             subjects without, between groups. Use it for an adverse event between treatments; use
             %chisq for the categories of a response, and %cmh for a test within strata. Every
             subject of denom= counts, with a record in data= or without. A subject with a missing
             group in denom= is not used. With exact=no the macro gives the Pearson chi-square test
             of the same table. The macro writes a result: a data set with one row per number (the
             result shape, see %stack).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/fisher/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %fisher */
* Tests the subjects with an event against those without in each class: one p value per class.;
%fisher(
     data   = adae
   , denom  = adsl
   , where  = (trtemfl = 'Y')
   , by     = trt01a
   , within = aebodsys
   , out    = soc_test
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=soc_test (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %fisher above and run the program again. Its parameters:

   data          The input data set: the records (adverse events), with USUBJID (required)
   denom         The subjects, one row each, with USUBJID and the variable of by=: a data set, with
                 data set options if needed, such as denom = adsl(where = (saffl = 'Y')) (required)
   where         The records to use: a condition in parentheses, such as where = (trtemfl = 'Y')
                 (optional)
   by            The groups to compare: one variable of denom= (required)
   within        One test in each group of these variables of data=, separated by blanks, such as
                 each preferred term (within = aedecod) (optional)
   exact         no: the Pearson chi-square test of the same table instead of Fisher's exact test
                 (default: yes)
   stats         The statistic pval and the pattern of its printed number, such as stats =
                 pval="X.XXXX" (default: pval="X.XXX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _fisher_* (default: no)
*/
