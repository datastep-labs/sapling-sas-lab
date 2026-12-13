/* PROGRAM   table_shift.sas
   book      Sapling SAS macros: play with %table_shift
   purpose   Makes a shift table in one call: the subjects in each category at baseline against each
             category after baseline. Use %table_ae for the subjects by nested levels of events; to
             add a block that it does not make, start from its long program (show=). The rows are
             the levels of within= (such as the parameter and the visit), then the category at
             baseline, then the category after it, in one %freq. The percent is of the subjects of
             the group that have a record in the records used. The long program is the program the
             macro writes and runs: the population, the records, one %freq, %stack and %table, the
             calls a person would write by hand. The macro computes nothing itself. These data sets
             stay in WORK, for a change and a second print: - <name>_shift: the result, one row per
             number (the result shape, see %stack) - <name>: the stacked results - <name>_cols: the
             columns (%columns) - <name>_display: the display data set, one row per printed line
             (%layout) The global macro variable <name>_print keeps the call of %print: change
             <name>_display, then print again with %print(&<name>_print.).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/table_shift/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %table_shift */
* Makes the shift table of the normal range at Week 12 and Week 24, with every planned level.;
%table_shift(
     data   = adlb
   , where  = (avisit IN ('Week 12' 'Week 24'))
   , within = paramcd avisit
   , by     = trt01a
   , order  = trt01an
   , levels = 'LOW' 'NORMAL' 'HIGH'
   , title  = "Table 14.8.1 Shift from baseline of the normal range"
   , file   = &spl_out./tlf/t14_8_1
 )
* Shifts to the highest value after baseline, with a label of the block and a Total column.;
%table_shift(
     data   = adlb
   , adsl   = adsl
   , where  = (avisit = 'POST-BASELINE MAXIMUM')
   , within = paramcd
   , by     = trt01a
   , keep   = param
   , order  = trt01an
   , levels = 'LOW' 'NORMAL' 'HIGH'
   , total  = yes
   , label  = "Baseline by the highest value after baseline"
   , title  = "Table 14.8.2 Shift to the highest value after baseline"
   , file   = &spl_out./tlf/t14_8_2
 )

/* Try it: change the call of %table_shift above and run the program again. Its parameters:

   data          The input data set: the records, with USUBJID (required)
   adsl          The subjects: a data set with one row per subject. It gives the population and the
                 N of each column, and its variables are merged onto the records by USUBJID. When
                 not given, the N of a column is the subjects of its records. (optional)
   pop           The population: a condition on adsl= in parentheses, such as pop = (saffl = 'Y').
                 It is used only with adsl=. (optional)
   where         The records to use: a condition in parentheses, such as where = (trtemfl = 'Y')
                 (optional)
   var           Two variables, separated by a blank: the category at baseline, then the category
                 after baseline (default: BNRIND ANRIND)
   within        The levels above the two variables of var=, nested in their order and separated by
                 blanks, such as within = paramcd avisit (optional)
   by            The groups of the columns: one character variable, such as by = trt01a (required)
   keep          Other variables to keep for the names and the order of the rows, separated by
                 blanks (keep= of %freq), such as keep = param avisitn (optional)
   order         The numeric twin of by=, such as order = trt01an: it gives the order of the columns
                 (optional)
   levels        The planned categories of both variables of var=: values in quotes, separated by
                 blanks, such as levels = 'LOW' 'NORMAL' 'HIGH'. A planned category has a row also
                 without a subject; a record of another category is not counted (levels= of %freq).
                 (optional)
   total         yes: add the column Total, all groups together (default: no)
   format        The labels of the categories: pairs of a variable and a format, as in a FORMAT
                 statement (format = sex $sexf. race $racef.), as format= of %layout (optional)
   name          The name of the table: the first part of the names of its data sets, such as name =
                 t14_3_01. When not given, the last part of file= is used; without file=, name= is
                 required. (optional)
   show          yes: write the long program to the log. A file path, without quotes: write the long
                 program to that file. In both cases the macro runs it. (default: no)
   label         The label of the block in the table: a text in quotes (optional)
   stats         The statistics, each name with its pattern, separated by blanks (stats= of %freq)
                 (optional)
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
