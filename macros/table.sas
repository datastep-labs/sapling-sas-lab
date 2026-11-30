/* PROGRAM   table.sas
   book      Sapling SAS macros: play with %table
   purpose   Makes a table from the stacked results in one call: %columns, %ard, %layout and %print,
             in that order. Use %table when the defaults of the four steps fit; call %columns, %ard,
             %layout and %print one by one to change a step between them. It passes them the same
             parameters as the separate calls and adds no logic of its own. The display data set is
             the data set %layout writes: one row per printed line, one column per printed column.
             The numbers file is the CSV file of %ard with every number of the table; the macro
             writes it only with file=, because it belongs to an output. The columns <data>_cols and
             the display data set out= stay in WORK. With setup=, a global macro variable also keeps
             the call of %print for out=: change out=, then print again with %print(&<setup>.).
             Without file=, the macro prints nothing: change out=, then call %print(&<setup>.,
             file=...).
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/table/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas";

/* the example of %table */
* Runs columns, ard, layout and print in one call: the same table as the long program.;
%table(
     data   = t14_2_1
   , n      = adsl
   , var    = trt01a
   , order  = trt01an
   , total  = yes
   , format = sex $sexf.
   , file   = &spl_out./tlf/t14_2_1_table
   , setup  = t14_2_1_table_print
 )

/* Try it: change the call of %table above and run the program again. Its parameters:

   data          The results stacked by %stack: one data set in the result shape (required)
   n             The population for the N of each column: a data set with one row per subject (n= of
                 %columns). When not given, the columns have no N. (optional)
   var           The column variable of the results: one variable, such as var = trt01a (required)
   order         The numeric twin of var= in the data set of n=, such as order = trt01an: it gives
                 the order of the columns (optional)
   total         yes: the results have the group Total, and it is the last column (total= of
                 %columns). A text in quotes is another name for the Total. (default: no)
   format        The labels of the categories: pairs of a variable and a format, as in a FORMAT
                 statement (format = sex $sexf. race $racef.), as format= of %layout (optional)
   label         The labels of the columns: pairs name="text", separated by blanks (label= of
                 %print) (optional)
   rows          The number of rows a page holds: %print keeps the rows of one level on one page
                 when they fit (default: 40)
   file          The output file without its extension: the macro writes <file>.rtf, <file>.lst and
                 the numbers file <out>/ard/<last part of file>.csv. When not given, nothing is
                 printed. (optional)
   nodata        The text printed when the table has no row: a text in quotes (optional)
   setup         The name of a global macro variable that keeps the call of %print for out=. When
                 not given, no macro variable is left. (optional)
   out           The name of the display data set. When not given, it is <data>_display. (optional)
   debug         yes: keep the work data sets of the macros that %table calls (default: no)
*/
