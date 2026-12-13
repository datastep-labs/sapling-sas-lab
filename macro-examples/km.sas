/* PROGRAM   km.sas
   book      Sapling SAS macros: play with %km
   purpose   Returns the Kaplan-Meier summary of a time in each group: subjects, events, the median
             time and its confidence limits. Use %kmplot to draw the curve, and %table_tte for the
             whole table of a time to event in one call. The macro writes a result: a data set with
             one row per number (the result shape, see %stack). The statistics are n (the subjects),
             events, median, lcl and ucl. The limits of the median are those of Brookmeyer and
             Crowley, from PROC LIFETEST. A median or a limit that the curve does not reach has a
             missing VALUE and the TEXT NE (not estimable). Without time=, lcl and ucl are the
             limits of the median. With time=, surv is the survival at that time in percent, and lcl
             and ucl are the limits of that survival, in percent, not of the median; the default
             stats= has no surv, so give stats= with surv to show it. A record with a missing time
             or a missing group is not used. CNSR 0 is an event and any positive value is a
             censoring, as in ADaM, where the value names the reason of the censoring: a CNSR of 2
             is censored as 1 is. A record used with a missing or negative CNSR stops the macro with
             an ERROR. In the first example n of Placebo is 85, while the column N of Placebo in
             %table_tte with adsl= is 86: the 2 subjects with a missing TRTEDT (one Placebo, one Low
             Dose) have no event and no censoring date, so %tte gives them no record in adttde.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/km/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte (their code is in _examples/)
   */
%INCLUDE "_examples/tte.sas";

/* the example of %km */
* Gives n, events, the median and its limits of each group: NE is a median not reached.;
%km(
     data  = adttde
   , var   = aval
   , by    = trt01a
   , label = "Time to the first skin event (days)"
   , out   = ttde_km
 )
* Gives the percent of subjects alive at day 182 and its limits, with the patterns of stats=.;
%km(
     data  = adtte
   , where = (paramcd = 'OS')
   , var   = aval
   , by    = trt01p
   , time  = 182
   , stats = n="XX" events="XX" surv="XX.X" lcl="XX.X" ucl="XX.X"
   , out   = os_km
 )
* Uses conftype=loglog: only the lower limit of Low Dose changes, 51 to 48.;
%km(
     data     = adttde
   , var      = aval
   , by       = trt01a
   , conftype = loglog
   , out      = ttde_kmll
 )
* Gives the survival at day 182 with 90 percent limits, narrower than the 95 percent limits.;
%km(
     data  = adttde
   , var   = aval
   , by    = trt01a
   , time  = 182
   , level = 0.90
   , stats = n events surv lcl ucl
   , out   = ttde_km90
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ttde_km (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %km above and run the program again. Its parameters:

   data          The input data set: one record per subject, with the time and the censoring
                 variable (required)
   where         The records to use: a condition in parentheses, such as where = (paramcd = 'TTDE')
                 (optional)
   var           The time: one numeric variable, such as aval (required)
   by            The groups: one variable (required)
   cnsr          The censoring variable: one numeric variable, 0 for an event and a positive value
                 for a censoring (the ADaM CNSR: 1, 2 ... name the reason). A missing or negative
                 value on a record used stops the macro with an ERROR. (default: CNSR)
   time          One time at which to give the survival: a number, such as time = 180. When not
                 given, the result has no survival. (optional)
   conftype      The transformation of the confidence interval: linear, log or loglog, as CONFTYPE=
                 of PROC LIFETEST (the default of PROC LIFETEST itself is loglog) (default: linear)
   level         The confidence level: a number between 0 and 1 (default: 0.95)
   stats         The statistics, in the order of the rows: each name with its pattern of the printed
                 number, separated by blanks. The names are n, events, median, lcl, ucl and, with
                 time=, surv. A name without a pattern takes its default pattern: see the table of
                 default patterns (How a number is kept and printed). (default: n="XX" events="XX"
                 median="XX.X" lcl="XX.X" ucl="XX.X")
   label         The label of the block in the table: a text in quotes. A block is the rows of one
                 call in the table. (optional)
   out           The name of the result data set (required)
   debug         yes: keep the work data sets _km_* (default: no)
*/
