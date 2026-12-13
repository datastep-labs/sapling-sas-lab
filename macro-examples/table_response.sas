/* PROGRAM   table_response.sas
   book      Sapling SAS macros: play with %table_response
   purpose   Makes a response table in one call: the responders in each group, and the comparisons
             of pairs of groups. Use %table_ae to count the subjects by levels of events; to add or
             change a block, start from its long program (show=). A block is the rows of one call in
             the table. The table has these blocks: - the responders, n (%), and the interval of the
             percent (%proportion) - with measure= rd, rr or or: the risk difference, the relative
             risk or the odds ratio of each pair, with its interval and p-value (%risk) - with
             covars=: the odds ratio adjusted for the covariates, with its interval and p-value
             (%logistic) The table has no Total column. The long program is the program the macro
             writes and runs: the population, the records, one call per block, %stack and %table,
             the calls a person would write by hand. The macro computes nothing itself. These data
             sets stay in WORK, for a change and a second print: - <name>_prop, <name>_<measure> and
             <name>_adj: the results, one row per number (the result shape, see %stack) - <name>:
             the stacked results - <name>_cols: the columns (%columns) - <name>_display: the display
             data set, one row per printed line (%layout) The global macro variable <name>_print
             keeps the call of %print: change <name>_display, then print again with
             %print(&<name>_print.).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/table_response/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %table_response */
* Makes the table of the responders with their limits and the risk difference of each pair.;
%table_response(
     data   = adrs
   , where  = (paramcd = 'RSP')
   , var    = avalc
   , by     = trt01a
   , order  = trt01an
   , diffci = newcombe
   , title  = "Table 14.3.2 Responders"
   , file   = &spl_out./tlf/t14_3_2
 )
* Asks for Wilson limits of each percent, the relative risk, and the odds ratio adjusted for age.;
%table_response(
     data    = adrs
   , where   = (paramcd = 'RSP')
   , var     = avalc
   , event   = "Y"
   , by      = trt01a
   , covars  = age
   , order   = trt01an
   , pairs   = "Xanomeline High Dose" "Placebo"
             # "Xanomeline Low Dose"  "Placebo"
   , ci      = wilson
   , measure = rr
   , title   = "Table 14.3.4 Responders: relative risk and odds ratio adjusted for age"
   , file    = &spl_out./tlf/t14_3_4
 )

/* Try it: change the call of %table_response above and run the program again. Its parameters:

   data          The input data set: the records, with USUBJID (required)
   adsl          The subjects: a data set with one row per subject. It gives the population and the
                 N of each column, and its variables are merged onto the records by USUBJID. When
                 not given, the N of a column is the subjects of its records. (optional)
   pop           The population: a condition on adsl= in parentheses, such as pop = (saffl = 'Y').
                 It is used only with adsl=. (optional)
   where         The records to use: a condition in parentheses, such as where = (trtemfl = 'Y')
                 (optional)
   var           The response: one variable with two values (required)
   event         The value of var= that is the event: a text in quotes (default: "Y")
   by            The groups of the columns: one character variable, such as by = trt01a (required)
   covars        The covariates, separated by blanks, such as covars = sitegr1: they add a block
                 with the odds ratio adjusted for them (%logistic). When not given, there is no such
                 block. (optional)
   order         The numeric twin of by=, such as order = trt01an: it gives the order of the columns
                 and of the groups in the comparisons (optional)
   pairs         The pairs of groups to compare, separated by #: each group in quotes, then the
                 group it is compared with ("Xanomeline High Dose" "Placebo"). When not given, each
                 later group is compared with each earlier one. (optional)
   ci            The interval of the percent of responders: clopper-pearson, wilson, wald or
                 agresti-coull (ci= of %proportion) (default: clopper-pearson)
   measure       rd (the risk difference), rr (the relative risk) or or (the odds ratio): the
                 comparison of %risk; none: no comparison (default: rd)
   diffci        The interval of a risk difference: wald, newcombe, miettinen-nurminen or
                 agresti-caffo (ci= of %risk). It is used only with measure = rd. (default: wald)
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
