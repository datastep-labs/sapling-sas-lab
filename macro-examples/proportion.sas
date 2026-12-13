/* PROGRAM   proportion.sas
   book      Sapling SAS macros: play with %proportion
   purpose   Returns the percent of subjects in each category and group, with its confidence
             interval by a method you name. Use %freq for counts and percents without an interval.
             The macro writes a result: a data set with one row per number (the result shape, see
             %stack). The statistics are n, pct, and lcl and ucl: the limits of the interval, in
             percent like pct. A subject is counted once in each category. The percent is of the
             subjects of the group in denom=. The interval comes from the BINOMIAL option of PROC
             FREQ.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/proportion/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %proportion */
* Gives the percent that completed and that discontinued, each with its Clopper Pearson limits.;
%proportion(
     data   = adsl
   , var    = eosstt
   , by     = trt01a
   , levels = eosstt 'COMPLETED' 'DISCONTINUED'
   , ci     = clopper-pearson
   , out    = eos_ci
 )
* Gives the percent of the best responses CR and PR of the N of denom=, with Wilson limits.;
%proportion(
     data   = adrs
   , denom  = adsl
   , where  = (paramcd = 'BOR')
   , var    = avalc
   , by     = trt01a
   , levels = avalc 'CR' 'PR'
   , ci     = wilson
   , out    = bor_ci
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=eos_ci (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %proportion above and run the program again. Its parameters:

   data          The input data set: the records, with USUBJID (required)
   denom         The subjects of the percent: a data set with one row per subject and the variable
                 of by=. When not given, the subjects of data= (without where=). (optional)
   where         The records to use: a condition in parentheses, such as where = (avisit = 'Week
                 24') (optional)
   var           The category: one variable (required)
   by            The groups: one variable, the columns of the table (required)
   levels        The planned categories: the variable, then its values in quotes (levels = avalc
                 'CR' 'PR'). A planned category without a subject shows with n = 0. (optional)
   ci            The method of the interval: clopper-pearson (the exact interval, CL=EXACT; exact is
                 another name for it), wilson (the score interval, CL=WILSON), wald (CL=WALD) or
                 agresti-coull (CL=AGRESTICOULL) (default: clopper-pearson)
   level         The confidence level: a number between 0 and 1 (level = 0.90) (default: 0.95)
   stats         The statistics, in the order of the rows: each name with its pattern of the printed
                 number, separated by blanks. The names are n, pct, lcl and ucl. A name without a
                 pattern takes its default pattern: see the table of default patterns (How a number
                 is kept and printed). (default: n="XX" pct="(XX.X%)" lcl="XX.X" ucl="XX.X")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _proportion_* (default: no)
*/
