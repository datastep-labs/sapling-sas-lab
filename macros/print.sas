/* PROGRAM   print.sas
   book      Sapling SAS macros: play with %print
   purpose   Prints a table or a listing with one PROC REPORT into an RTF file and a monospace
             listing file. It prints a table from its display data set (%layout), and a listing from
             its records; %table runs %columns, %ard, %layout and %print in one call. - The BY
             columns come first, and a repeated value is shown once. The VAR columns follow: numbers
             right aligned, text left aligned as written (its leading blanks kept). - A text column
             of var= wider than 40 characters wraps at a width of 40. - The header of a column is
             its pair of label=, else its HEAD_X variable on the page (with page=), else the label
             of the variable. A | in a header splits it into lines. - ODS wraps and pages the RTF.
             The rows of one value of together= stay on one page of the listing when they fit in
             rows=; a group that does not fit in what is left of a page starts a new page. - A table
             that is too wide for a page goes on in a second part, and the last BY column is
             repeated there. - With page=, each value of the page variable gets its own pages, in
             the same two files, under a BY statement, so that a title can name the value (OPTIONS
             NOBYLINE and TITLE2 "Sex: #BYVAL1"). - With no row, the report has one row: the text of
             nodata=. The setup of %layout (setup=) holds the parameters of a table: %print(&name.)
             prints its display data set again after a change. A parameter that is not in the setup
             is added after it: %print(&name., file=...). SAS stops a call that has a parameter
             twice: change that parameter in %layout.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/print/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* first, the results this example uses: made by the examples of %tte, %describe, %anova, %freq,
   %chisq, %cox, %stack, %columns, %layout (their code is in _examples/) */
%INCLUDE "_examples/tte.sas" "_examples/describe.sas" "_examples/anova.sas" "_examples/freq.sas"
  "_examples/chisq.sas" "_examples/cox.sas" "_examples/stack.sas" "_examples/columns.sas"
  "_examples/layout.sas";

/* the example of %print */
* Prints the display data set as RTF and as a listing: the rows of one block stay on one page.;
%print(
     data     = t14_2_1_display
   , by       = row
   , var      = c:
   , together = grp
   , label    = %STR(row=" ")
   , file     = &spl_out./tlf/t14_2_1
 )
* Prints one page per sex: the N of each column is that of the page, and the title names the sex.;
OPTIONS NOBYLINE;
TITLE1 "Table 14.1.1 Demographic characteristics by sex";
TITLE2 "Sex: #BYVAL1";
%print(
     data     = t14_1_1_display
   , by       = row
   , var      = c:
   , page     = sex
   , together = grp
   , label    = %STR(row=" ")
   , file     = &spl_out./tlf/t14_1_1_page
 )
* Resets the BY line and titles, sorts the events, prints the listing: USUBJID shown once each.;
OPTIONS BYLINE;
TITLE;
PROC SORT DATA=adae OUT=ae_listing; BY usubjid astdt aedecod; RUN;
%print(
     data = ae_listing
   , by   = usubjid
   , var  = trt01a aedecod astdt aesev
   , file = &spl_out./listings/l14_5_1
 )

/* Try it: change the call of %print above and run the program again. Its parameters:

   data          The rows to print: the display data set of %layout, or the records of a listing
                 (required)
   by            The left columns, printed first: variables separated by blanks. A repeated value is
                 shown once. (optional)
   var           The other columns, in the order of the print: variables separated by blanks. A list
                 such as c: or c1-c5 is allowed. (required)
   page          A variable: each value starts a new page, and #BYVAL1 in a title prints the value.
                 A variable HEAD_X gives the header of the column X on the page of its row.
                 (optional)
   together      A variable: the rows of one value stay on one page, such as together = grp of
                 %layout (optional)
   label         Column labels: name="text" pairs, separated by blanks, such as %STR(row=" "). A |
                 splits a header into lines. When not given, the labels of the variables are used.
                 (optional)
   rows          The rows of a page for together=: a positive whole number (default: 40)
   file          The output: a path without its extension. The macro writes <file>.rtf and
                 <file>.lst. (required)
   nodata        The text printed when there is no row: a text without quotes, as the default (a
                 quote in it is printed) (default: No data qualified)
   debug         yes: keep the work data sets _print_* (default: no)
*/
