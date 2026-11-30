/* PROGRAM   flag_if_any.sas
   book      Sapling SAS macros: play with %flag_if_any
   purpose   Flags with Y every row of each subject that has a record in another data set that meets
             a condition. Use %flag_first to flag one record of each group instead of a subject. The
             other subjects get N, or a blank with else=blank. The rows of data= keep their order.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/flag_if_any/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %flag_if_any */
* Copies the subjects with USUBJID and EOSSTT only.;
DATA sl;
  SET adsl;
  KEEP usubjid eosstt;
RUN;
* Sets COMPLFL to Y for a subject with a disposition record COMPLETED, else to N.;
%flag_if_any(
     data  = sl
   , from  = sdtm.ds
   , where = (dsdecod = 'COMPLETED')
   , new   = complfl
 )

/* Try it: change the call of %flag_if_any above and run the program again. Its parameters:

   data          The data set to change in place, such as adsl (required)
   from          The data set of the records, with USUBJID, such as adae (required)
   where         The condition on the records of from=, in parentheses, such as where = (aesev =
                 'SEVERE') (required)
   else          The value for the other subjects: N, or blank for a blank value (default: N)
   new           The name of the flag variable to make (required)
   debug         yes: keep the work data sets _flag_if_any_* (default: no)
*/
