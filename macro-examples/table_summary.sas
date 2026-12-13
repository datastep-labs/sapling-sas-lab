/* PROGRAM   table_summary.sas
   book      Sapling SAS macros: play with %table_summary
   purpose   Makes a summary table of the subjects in one call, such as demographics: one block per
             variable. Use %table_visit for the values of records at each visit; to add a block that
             it does not make, start from its long program (show=). A block is the rows of one
             variable in the table. Name the variables in vars=, in the order of the table: - a name
             alone (age): a numeric variable, described by %describe - a name and # (sex#): a
             categorical variable, counted by %freq - a name, # and a numeric variable
             (agegr1#agegr1n): a categorical variable whose categories are in the order of that
             variable A character variable without # stops the macro with an ERROR. The long program
             is the program the macro writes and runs: the population, one %describe or %freq per
             variable, %stack and %table, the calls a person would write by hand. The macro computes
             nothing itself. These data sets stay in WORK, for a change and a second print: -
             <name>_<variable>_summ: the result of each variable, one row per number (the result
             shape, see %stack) - <name>: the stacked results - <name>_cols: the columns (%columns)
             - <name>_display: the display data set, one row per printed line (%layout) The global
             macro variable <name>_print keeps the call of %print: change <name>_display, then print
             again with %print(&<name>_print.).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/table_summary/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %table_summary */
* Makes the demographic table from one row per subject: age as numbers, the categories as rows.;
%table_summary(
     data   = adam.adsl
   , where  = (saffl = 'Y')
   , vars   = age agegr1# sex# race# ethnic#
   , by     = trt01a
   , order  = trt01an
   , total  = yes
   , format = sex $sexf.
   , title  = "Table 14.2.1 Demographic characteristics" "Safety population"
   , file   = &spl_out./tlf/t14_2_1_summary
 )
* Names the blocks, plans a race with no subject and asks for Q1 and Q3: ASIAN has a row of 0.;
%table_summary(
     data     = adsl
   , vars     = age trtdurd race#
   , by       = trt01a
   , order    = trt01an
   , levels   = race 'WHITE' 'BLACK OR AFRICAN AMERICAN' 'ASIAN' 'AMERICAN INDIAN OR ALASKA NATIVE'
   , catstats = n pct
   , names    = age="Age (years)" trtdurd="Duration of treatment (days)" race="Race"
   , stats    = n mean sd median q1 q3 min max
   , title    = "Table 14.2.2 Age, duration of treatment and race"
   , file     = &spl_out./tlf/t14_2_2
 )

/* Try it: change the call of %table_summary above and run the program again. Its parameters:

   data          The input data set: the subjects, one row per subject, such as adsl (required)
   where         The population: a condition in parentheses, such as where = (saffl = 'Y')
                 (optional)
   vars          The variables of the table in its order, separated by blanks: a name alone for a
                 numeric variable, a name and # for a categorical one, such as vars = age sex#
                 agegr1#agegr1n (required)
   by            The groups of the columns: one character variable, such as by = trt01a (required)
   order         The numeric twin of by=, such as order = trt01an: it gives the order of the columns
                 (optional)
   levels        The planned categories of some categorical variables: each variable, then its
                 values in quotes (levels= of %freq), such as levels = sex 'F' 'M'. A planned
                 category has a row also without a subject. (optional)
   total         yes: add the column Total, all groups together (default: no)
   catstats      The statistics of a categorical variable, each name with its pattern (stats= of
                 %freq) (optional)
   names         The labels of the blocks: pairs variable="text", separated by blanks, such as names
                 = age="Age (years)". A block without a pair has the label of its variable, or its
                 name. (optional)
   format        The labels of the categories: pairs of a variable and a format, as in a FORMAT
                 statement (format = sex $sexf. race $racef.), as format= of %layout (optional)
   name          The name of the table: the first part of the names of its data sets, such as name =
                 t14_3_01. When not given, the last part of file= is used; without file=, name= is
                 required. (optional)
   show          yes: write the long program to the log. A file path, without quotes: write the long
                 program to that file. In both cases the macro runs it. (default: no)
   stats         The statistics of a numeric variable, each name with its pattern (stats= of
                 %describe) (optional)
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
