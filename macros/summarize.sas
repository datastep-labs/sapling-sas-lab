/* PROGRAM   summarize.sas
   book      Sapling SAS macros: play with %summarize
   purpose   Gives each subject the sum, mean, largest or smallest value of a variable over its
             records in another data set. Use %summarize_groups for one record per group instead of
             a new variable on each subject. A subject with no record gets a missing value. A sum of
             only missing values is missing. The rows of data= keep their order.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/summarize/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %summarize */
* Copies the subjects with USUBJID and TRTDURD only.;
DATA sl;
  SET adsl;
  KEEP usubjid trtdurd;
RUN;
* Takes the largest end day of the exposure records of each subject.;
%summarize(
     data  = sl
   , from  = sdtm.ex
   , value = exendy
   , stat  = max
   , new   = exlstdy
 )
* Takes the mean dose of the exposure records of each subject.;
%summarize(
     data  = sl
   , from  = sdtm.ex
   , value = exdose
   , stat  = mean
   , new   = exmdose
 )

/* Try it: change the call of %summarize above and run the program again. Its parameters:

   data          The data set to change in place, such as adsl (required)
   from          The data set of the records, with USUBJID. When the value is not a variable yet,
                 make it first in a DATA step. (required)
   value         The numeric variable of from= to summarize. To count records, give a 0/1 variable
                 and stat=sum; for "some record meets it" use stat=max, for "every record meets it"
                 stat=min. (required)
   stat          The statistic: sum, mean, max or min (default: sum)
   new           The name of the new variable (required)
   debug         yes: keep the work data sets _summarize_* (default: no)
*/
