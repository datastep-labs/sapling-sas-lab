/* PROGRAM   table_tte.sas
   book      Sapling SAS macros: play with %table_tte
   purpose   Makes a time-to-event table in one call: the Kaplan-Meier summary, the log-rank test
             and the hazard ratios. Use %kmplot for the Kaplan-Meier curves; to add or change a
             block, start from its long program (show=). A block is the rows of one call in the
             table. The table has these blocks: - the subjects, the events, and the median time with
             its 95% interval in each group (%km) - with time=: the percent without an event at that
             time and its limits (%km) - the log-rank test of the groups (%logrank) - the hazard
             ratio of each pair of groups from a Cox model, with its interval and p-value (%cox) The
             table has no Total column. The long program is the program the macro writes and runs:
             the population, the records, one call per block, %stack and %table, the calls a person
             would write by hand. The macro computes nothing itself. These data sets stay in WORK,
             for a change and a second print: - <name>_km, <name>_surv, <name>_lr and <name>_cox:
             the results, one row per number (the result shape, see %stack) - <name>: the stacked
             results - <name>_cols: the columns (%columns) - <name>_display: the display data set,
             one row per printed line (%layout) The global macro variable <name>_print keeps the
             call of %print: change <name>_display, then print again with %print(&<name>_print.).
             CNSR 0 is an event and any positive value is a censoring, as in ADaM, where the value
             names the reason of the censoring: a CNSR of 2 is censored as 1 is. A record used with
             a missing or negative CNSR stops the macro with an ERROR. In the second example the
             column N of Placebo is 86 (from adsl=) while n of the Kaplan-Meier block is 85: the 2
             subjects with a missing TRTEDT have no event and no censoring date, so %tte gives them
             no record in adttde.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/table_tte/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte (their code is in _examples/)
   */
%INCLUDE "_examples/tte.sas";

/* the example of %table_tte */
* Makes the table of the time to the event: Kaplan Meier, the log rank test and the hazard ratio.;
%table_tte(
     data  = adttde
   , by    = trt01a
   , order = trt01an
   , pairs = "Xanomeline High Dose" "Placebo"
   , title = "Table 14.6.1 Time to the first skin event"
   , file  = &spl_out./tlf/t14_6_1
 )
* Takes the N of each column from adsl= and stratifies the test and the Cox model by sex.;
%table_tte(
     data   = adttde
   , adsl   = adsl
   , by     = trt01a
   , strata = sex
   , order  = trt01an
   , title  = "Table 14.6.2 Time to the first skin event, stratified by sex"
   , file   = &spl_out./tlf/t14_6_2
 )

/* Try it: change the call of %table_tte above and run the program again. Its parameters:

   data          The input data set: the records, with USUBJID (required)
   adsl          The subjects: a data set with one row per subject. It gives the population and the
                 N of each column, and its variables are merged onto the records by USUBJID. When
                 not given, the N of a column is the subjects of its records. (optional)
   pop           The population: a condition on adsl= in parentheses, such as pop = (saffl = 'Y').
                 It is used only with adsl=. (optional)
   where         The records to use: a condition in parentheses, such as where = (trtemfl = 'Y')
                 (optional)
   var           The time: one numeric variable (default: AVAL)
   cnsr          The censoring variable: one numeric variable, 0 for an event and a positive value
                 for a censoring (the ADaM CNSR: 1, 2 ... name the reason). A missing or negative
                 value on a record used stops the macro with an ERROR. (default: CNSR)
   by            The groups of the columns: one character variable, such as by = trt01a (required)
   time          A time: adds a block with the percent without an event at that time and its limits
                 (time= of %km), such as time = 182 (optional)
   strata        The strata of the log-rank test and of the Cox model: variables separated by
                 blanks, such as strata = sitegr1 (optional)
   order         The numeric twin of by=, such as order = trt01an: it gives the order of the columns
                 and of the groups in the comparisons (optional)
   pairs         The pairs of groups to compare, separated by #: each group in quotes, then the
                 group it is compared with ("Xanomeline High Dose" "Placebo"). When not given, each
                 later group is compared with each earlier one. (optional)
   format        The labels of the categories: pairs of a variable and a format, as in a FORMAT
                 statement (format = sex $sexf. race $racef.), as format= of %layout (optional)
   name          The name of the table: the first part of the names of its data sets, such as name =
                 t14_3_01. When not given, the last part of file= is used; without file=, name= is
                 required. (optional)
   show          yes: write the long program to the log. A file path, without quotes: write the long
                 program to that file. In both cases the macro runs it. (default: no)
   title         The titles of the table: one text in quotes per line (TITLE1, TITLE2 ...). They
                 hold for this table only. When not given, the TITLE statements in force in the
                 program are used. (optional)
   footnote      The footnotes of the table: one text in quotes per line (FOOTNOTE1, FOOTNOTE2 ...).
                 They hold for this table only. When not given, the FOOTNOTE statements in force in
                 the program are used. (optional)
   file          The output file without its extension: the macro writes <file>.rtf, <file>.lst and
                 the numbers file. When not given, nothing is printed. (optional)
   debug         yes: keep the work data sets of the macros that the long program calls (default:
                 no)
*/
