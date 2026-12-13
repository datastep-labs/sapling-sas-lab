/* PROGRAM   csv.sas
   book      Sapling SAS macros: play with %csv
   purpose   Writes the records of a listing, or the numbers of a figure, to a CSV file. Use %ard
             for the numbers of a table. The first line has the names of the variables, in upper
             case; then one line per record, in the order of the data. The values are written with
             their formats, so that a second program, in SAS or R, can compare its listing or figure
             with this file.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/csv/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %csv */
* Writes the listing as a CSV file: the names of var= in the first line, then one line per record.;
%csv(data=adae, var=trt01a usubjid aedecod astdt, file=l14_5_1)

/* Try it: change the call of %csv above and run the program again. Its parameters:

   data          The records: the data set of the listing, or out= of a figure macro (required)
   var           The variables to write: names separated by blanks, in the order of the columns
                 (required)
   folder        The folder in the outputs: listings or figures (default: listings)
   file          The name of the CSV file, without its extension (required)
*/
