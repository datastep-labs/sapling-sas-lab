/* PROGRAM   rate.sas
   book      Sapling SAS macros: play with %rate
   purpose   Returns the exposure-adjusted incidence rate of each group, with its exact Poisson
             confidence limits. Use %freq for the percent of subjects with an event, and %rateratio
             to compare the rates of two groups. The macro writes a result: a data set with one row
             per number (the result shape, see %stack). The statistics: - n: the subjects with a
             record (PROC FREQ); events: every record - exposure: the sum of the exposure of the
             subjects of the group in denom= (PROC MEANS) - rate: n (or events with count=events)
             divided by the exposure, times per= - lcl, ucl: the exact Poisson limits, the
             chi-square quantiles (CINV) of 2n and 2(n + 1) degrees of freedom, halved, divided by
             the exposure, times per=
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/rate/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %rate */
* Gives the subjects with an event per 100 patient years, with the exposure and the limits.;
%rate(
     data     = adae
   , denom    = adsl(WHERE=(trtdurd > 0))
   , where    = (trtemfl = 'Y')
   , by       = trt01a
   , exposure = trtdurd / 365.25
   , out      = ae_rate
 )
* Counts the events, not the subjects, with count=events: a subject adds each of its events.;
%rate(
     data     = adae
   , denom    = adsl(WHERE=(trtdurd > 0))
   , where    = (trtemfl = 'Y')
   , by       = trt01a
   , exposure = trtdurd / 365.25
   , count    = events
   , out      = ae_events
 )
* Gives the rate of severe events per 1000 patient years with per=1000.;
%rate(
     data     = adae
   , denom    = adsl(WHERE=(trtdurd > 0))
   , where    = (trtemfl = 'Y' AND aesev = 'SEVERE')
   , by       = trt01a
   , exposure = trtdurd / 365.25
   , per      = 1000
   , out      = ae_rate1000
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ae_rate (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %rate above and run the program again. Its parameters:

   data          The input data set: the records of the events, with USUBJID (required)
   denom         The subjects of the groups with their exposure: a data set with one row per
                 subject, USUBJID and the variable of by= (required)
   where         The records to use: a condition in parentheses, such as where = (trtemfl = 'Y')
                 (optional)
   by            The groups: one variable, in data= and in denom= (required)
   exposure      The exposure of a subject: a numeric variable of denom=, or an expression of its
                 variables (exposure = trtdur / 365.25 gives years) (required)
   count         What the rate counts: subjects (the subjects with a record, each once) or events
                 (every record) (default: subjects)
   per           The units of exposure of the rate: a number (per = 1000 gives the rate per 1000
                 patient-years). The row label of %layout reads "Rate per 100 patient-years"; with
                 another per=, change LABEL in the display data set. (default: 100)
   level         The confidence level: a number between 0 and 1 (level = 0.90) (default: 0.95)
   stats         The statistics, in the order of the rows: each name with its pattern of the printed
                 number, separated by blanks. The names are n, events, exposure, rate, lcl and ucl.
                 When not given: n (events with count=events), exposure, rate, lcl and ucl. A name
                 without a pattern takes its default pattern: see the table of default patterns (How
                 a number is kept and printed). (optional)
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _rate_* (default: no)
*/
