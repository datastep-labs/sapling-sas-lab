/* PROGRAM   import_xpt.sas
   book      Sapling SAS macros: play with %import_xpt
   purpose   Copies SAS transport files (XPORT version 5, .xpt) into SAS data sets in a folder. The
             macro stands alone: a program can include it without the library (00_import.sas). So it
             calls no other macro of the library and writes no begin and end lines in the log. A
             member is read from <dir>/<member>.xpt; when that file does not exist, from the same
             name in lower case.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/import_xpt/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %import_xpt */
* Copies the six ADaM transport files of the example data into SAS data sets of one folder.;
%import_xpt(
     dir     = &spl_root./data
   , members = adsl adae advs adlb adtte adrs
   , out     = &spl_root./adam
 )

/* Try it: change the call of %import_xpt above and run the program again. Its parameters:

   dir           The folder of the transport files: a path without quotes (required)
   members       The names of the data sets to read: one name or several, separated by blanks
                 (members = dm ae vs). The file of VTXC is VTXC.xpt or, when that does not exist,
                 vtxc.xpt. (required)
   out           The folder that gets the data sets: a path without quotes. The folder must exist.
                 (required)
*/
