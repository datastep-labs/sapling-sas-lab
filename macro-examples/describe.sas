/* PROGRAM   describe.sas
   book      Sapling SAS macros: play with %describe
   purpose   Returns the descriptive statistics of a numeric variable in each group: n, mean, SD,
             median, minimum and maximum. Use %freq for the subjects of each category of a variable.
             The macro writes a result: a data set with one row per number (the result shape, see
             %stack). Only the values that are not missing count. Q1, Q3 and the standard error come
             when stats= asks for them. The default pattern of min and max is XX, a whole number: a
             lab value of 3.9 prints as 4. Give min="XX.X" max="XX.X" in stats= for values with
             decimals.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/describe/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %describe */
* Summarizes age in each group and in the Total: n, mean, SD, median, minimum and maximum.;
%describe(
     data  = adsl
   , var   = age
   , by    = trt01a
   , total = yes
   , label = "Age (years)"
   , out   = age_describe
 )
* Uses three BY variables: one row per group, parameter, visit and statistic, with PARAM kept.;
%describe(
     data  = advs
   , where = (anl01fl = 'Y')
   , var   = aval
   , by    = trt01a paramcd avisit
   , keep  = param avisitn
   , out   = vs
 )
* Adds the SE, Q1 and Q3 and calls the Total All subjects: the rows keep the order of stats=.;
%describe(
     data  = advs
   , where = (paramcd = 'WEIGHT' AND ablfl = 'Y')
   , var   = aval
   , by    = trt01a
   , total = "All subjects"
   , stats = n mean sd se median q1 q3 min="XX.X" max="XX.X"
   , label = "Weight at baseline (kg)"
   , out   = wt_describe
 )
* Adds sex as a second BY variable: the rows of each group and sex, for a page per sex.;
%describe(
     data  = adsl
   , var   = age
   , by    = trt01a sex
   , total = yes
   , label = "Age (years)"
   , out   = age_sex
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=age_describe (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %describe above and run the program again. Its parameters:

   data          The input data set (required)
   where         The records to use: a condition in parentheses, such as where = (anl01fl = 'Y').
                 When not given, all records are used. (optional)
   var           The variable to describe: one numeric variable (required)
   by            The groups: one variable or several, separated by blanks. The first variable gives
                 the columns of the table; the others give its rows, such as a parameter and a visit
                 (by = trt01a paramcd avisit). (required)
   keep          Other variables to keep in the result, separated by blanks, for the names and the
                 order of the rows (keep = param avisitn). Each gets its largest value in the group
                 (the ID statement of PROC MEANS). (optional)
   total         yes: add the group "Total", all groups of the first BY variable together. A text in
                 quotes gives the Total another name ("All subjects"). A record with a missing group
                 is counted in no group and not in the Total. (default: no)
   qntldef       The definition of the quantiles: a number from 1 to 5, as QNTLDEF= of PROC MEANS (5
                 is the default of SAS) (default: 5)
   stats         The statistics, in the order of the rows: each name with its pattern of the printed
                 number, separated by blanks. The names are n, mean, sd, median, min, max, q1, q3
                 and se. A name without a pattern takes its default pattern: XX for n, min and max;
                 XX.X for mean, median, q1 and q3; XX.XX for sd and se. (default: n="XX" mean="XX.X"
                 sd="XX.XX" median="XX.X" min="XX" max="XX")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _describe_* (default: no)
*/
