/* PROGRAM   table_ae.sas
   book      Sapling SAS macros: play with %table_ae
   purpose   Makes a table of the subjects with adverse events by system organ class and preferred
             term in one call. Use it for any count of subjects by nested levels of records; to add
             a block that it does not make, start from its long program (show=). The long program is
             the program the macro writes and runs: the population, the records, one %freq, %stack
             and %table, the calls a person would write by hand. The macro computes nothing itself.
             A subject is counted once in each row, and the percent is of the subjects of the group.
             These data sets stay in WORK, for a change and a second print: - <name>_ae: the result,
             one row per number (the result shape, see %stack) - <name>: the stacked results -
             <name>_cols: the columns (%columns) - <name>_display: the display data set, one row per
             printed line (%layout) The global macro variable <name>_print keeps the call of %print:
             change <name>_display, then print again with %print(&<name>_print.). The table has one
             block: a system organ class is a heading over its terms and prints without a count, and
             there is no row of the subjects with any TEAE. To add them, write the long program with
             show=, and add before the block of the terms in %stack a %freq without var= (any event)
             and a %freq with var=aebodsys (the subjects of each class), with denom= the population,
             as the how-to guide "Make an adverse event table" shows.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/table_ae/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %table_ae */
* Makes the table of the subjects with an event by class and term, each term by its subjects.;
%table_ae(
     data  = adam.adae
   , adsl  = adam.adsl
   , pop   = (saffl = 'Y')
   , where = (trtemfl = 'Y')
   , var   = aebodsys aedecod
   , by    = trt01a
   , order = trt01an
   , sort  = frequency
   , label = "Treatment-emergent adverse events"
   , title = "Table 14.5.2 Treatment-emergent adverse events by SOC and PT"
   , file  = &spl_out./tlf/t14_5_2
 )
* Keeps the terms that reach 5 percent in a group, with the events and a Total column.;
%table_ae(
     data      = adae
   , adsl      = adsl
   , where     = (trtemfl = 'Y')
   , var       = aedecod
   , by        = trt01a
   , order     = trt01an
   , sort      = frequency
   , threshold = 5
   , total     = yes
   , label     = "Subjects with an event, n (%) and events"
   , stats     = n pct events
   , title     = "Table 14.5.3 Common treatment-emergent adverse events"
   , file      = &spl_out./tlf/t14_5_3
 )

/* Try it: change the call of %table_ae above and run the program again. Its parameters:

   data          The input data set: the records, with USUBJID (required)
   adsl          The subjects: a data set with one row per subject. It gives the population and the
                 N of each column, and its variables are merged onto the records by USUBJID. When
                 not given, the N of a column is the subjects of its records. (optional)
   pop           The population: a condition on adsl= in parentheses, such as pop = (saffl = 'Y').
                 It is used only with adsl=. (optional)
   where         The records to use: a condition in parentheses, such as where = (trtemfl = 'Y')
                 (optional)
   var           The variables of the rows, nested in their order and separated by blanks, such as
                 var = aebodsys aedecod (required)
   by            The groups of the columns: one character variable, such as by = trt01a (required)
   order         The numeric twin of by=, such as order = trt01an: it gives the order of the columns
                 (optional)
   sort          frequency: the rows of the last variable of var= in the order of their subjects,
                 the most first (order=frequency of %freq). When not given, the rows are in the
                 order of their values. (optional)
   threshold     A percent: keep only the rows whose percent of subjects reaches it in at least one
                 group (threshold= of %freq), such as threshold = 5 (optional)
   total         yes: add the column Total, all groups together (default: no)
   format        The labels of the categories: pairs of a variable and a format, as in a FORMAT
                 statement (format = sex $sexf. race $racef.), as format= of %layout (optional)
   name          The name of the table: the first part of the names of its data sets, such as name =
                 t14_3_01. When not given, the last part of file= is used; without file=, name= is
                 required. (optional)
   show          yes: write the long program to the log. A file path, without quotes: write the long
                 program to that file. In both cases the macro runs it. (default: no)
   label         The label of the block in the table: a text in quotes (optional)
   stats         The statistics, each name with its pattern, separated by blanks (stats= of %freq),
                 such as stats = n pct events (optional)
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
