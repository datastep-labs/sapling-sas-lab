/* PROGRAM   freq.sas
   book      Sapling SAS macros: play with %freq
   purpose   Counts the subjects in each category and group, with their percent of the subjects of
             the group. Use %proportion when the percent needs a confidence interval, and %worst for
             the worst grade of each subject. The macro writes a result: a data set with one row per
             number (the result shape, see %stack). A subject is counted once in each cell. A record
             with a missing group or category is not counted. The percent is of the subjects of the
             group in denom=. Without var=, the macro counts the subjects with any record. The name
             events in stats= adds the number of records of each cell.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/freq/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %freq */
* Counts each sex in each group and in the Total: n and the percent of the subjects of the group.;
%freq(
     data  = adsl
   , var   = sex
   , by    = trt01a
   , total = yes
   , label = "Sex"
   , out   = sex_freq
 )
* Counts subjects and events of each term under its class: the percent uses the N of denom=.;
%freq(
     data  = adae
   , denom = adsl
   , where = (trtemfl = 'Y')
   , var   = aebodsys aedecod
   , by    = trt01a
   , stats = n pct events
   , out   = teae
 )
* Counts the shift at Week 24 with planned levels: a level without a subject has a row of 0.;
%freq(
     data   = adlb
   , denom  = adsl
   , where  = (avisit = 'Week 24')
   , var    = paramcd bnrind anrind
   , by     = trt01a
   , levels = bnrind 'LOW' 'NORMAL' 'HIGH' anrind 'LOW' 'NORMAL' 'HIGH'
   , out    = shift
 )
* Keeps the terms that reach 5 percent in a group: AEDECODN ranks them, the most subjects first.;
%freq(
     data      = adae
   , denom     = adsl
   , where     = (trtemfl = 'Y')
   , var       = aedecod
   , by        = trt01a
   , threshold = 5
   , order     = frequency
   , out       = common
 )
* Adds sex as a second BY variable: the age groups of each group and sex, for a page per sex.;
%freq(
     data  = adsl
   , var   = agegr1
   , by    = trt01a sex
   , total = yes
   , label = "Age group"
   , out   = agegr_sex
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=sex_freq (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %freq above and run the program again. Its parameters:

   data          The input data set: the records to count, with USUBJID (required)
   denom         The subjects of each group: the N of the percent and the columns. A data set with
                 one row per subject and the variables of by=; data set options are allowed:
                 adsl(where=(saffl = 'Y')). When not given, the subjects of data= (without where=).
                 (optional)
   where         The records to count: a condition in parentheses, such as where = (trtemfl = 'Y')
                 (optional)
   var           The categories: one variable or several, separated by blanks, nested in their order
                 (var = aebodsys aedecod: a term within its class). When not given, the macro counts
                 the subjects with any record. (optional)
   by            The groups: one variable or several, separated by blanks. The first variable gives
                 the columns of the table; the others give its rows or its pages (by = trt01a sex,
                 with page= of %layout). (required)
   keep          Other variables to keep with the categories for their names and order, separated by
                 blanks. PARAM and PARAMN go with PARAMCD, AVISITN with AVISIT, any <V>N with V.
                 Each gets the value of the first record of its category. (optional)
   levels        The planned categories of some variables of var=: each variable followed by its
                 values in quotes (levels = bnrind 'LOW' 'NORMAL' 'HIGH'). A planned category shows
                 also without a subject; a record of another category is not counted. The rows of a
                 planned variable V follow the order given, through its twin VN (1, 2 ...) in out=,
                 unless keep= has VN. The categories of the other variables come from the records
                 counted. (optional)
   total         yes: add the group "Total", all groups of the first BY variable together. A text in
                 quotes gives the Total another name ("All subjects"). The first BY variable must be
                 character. (default: no)
   threshold     A percent (threshold = 5): keep only the categories with this percent of the
                 subjects or more in at least one group (the Total counts as a group). The macro
                 compares the percent itself, not its rounded text. (optional)
   order         frequency: order the rows of orderof= by their subjects, the most first, and equal
                 counts by their value. The rank goes into the twin <V>N, and %print orders the rows
                 by it. When not given, the rows are in the order of the values. (optional)
   orderof       The variable of var= whose rows order=frequency ranks: one variable. When not
                 given, the last variable of var=. (optional)
   orderby       The group whose subjects rank the rows for order=frequency: a value of the first BY
                 variable, in quotes (orderby = "Placebo"). When not given, all groups together,
                 without the Total. (optional)
   stats         The statistics, in the order of the rows: each name with its pattern of the printed
                 number, separated by blanks. The names are n, pct and events. A name without a
                 pattern takes its default pattern: see the table of default patterns (How a number
                 is kept and printed). (default: n="XX" pct="(XX.X%)")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _freq_* (default: no)
*/
