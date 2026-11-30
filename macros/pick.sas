/* PROGRAM   pick.sas
   book      Sapling SAS macros: play with %pick
   purpose   Gives each subject the value of its first or last record in another data set, as a new
             variable. Use %merge_subject when the other data set has one row per subject. Use
             %flag_first to flag a record instead of copying a value. The records of a subject are
             sorted by order=, and which= takes the first or the last one. A missing sort key sorts
             last. The rows of data= keep their order. A subject with no record in from= gets a
             missing value. When data= has the variable new= already, the new values replace it and
             the log says so.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/pick/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %pick */
* Copies the subjects with USUBJID and TRTSDT only.;
DATA sl;
  SET adsl;
  KEEP usubjid trtsdt;
RUN;
* Takes the date of the first exposure record of each subject, as a text of 10.;
%pick(
     data   = sl
   , from   = sdtm.ex
   , value  = exstdtc
   , order  = exstdtc exseq
   , which  = first
   , length = $10
   , new    = exfstdtc
 )
* Takes the dose of the last exposure record of each subject.;
%pick(
     data  = sl
   , from  = sdtm.ex
   , value = exdose
   , order = exstdtc exseq
   , which = last
   , new   = exldose
 )
* Keeps the disposition event of each subject: one record per subject.;
DATA ds_eos;
  SET sdtm.ds;
  WHERE dscat = 'DISPOSITION EVENT';
RUN;
* Takes the disposition term: unique=yes checks one record per subject, so no order is needed.;
%pick(
     data   = sl
   , from   = work.ds_eos
   , value  = dsdecod
   , unique = yes
   , new    = dcdecod
 )

/* Try it: change the call of %pick above and run the program again. Its parameters:

   data          The data set to change in place, such as adsl (required)
   from          The data set of the records, with USUBJID. When the value or a sort key is not a
                 variable yet (a date from a text, a difference), make it first in a DATA step.
                 (required)
   value         The variable of from= that gives the value (required)
   order         The sort keys within a subject: variables separated by blanks; write descending
                 before a key as in a BY statement (order = descending astdt). When not given, the
                 records keep the order they have in from=. (optional)
   which         first or last: the record of the subject that gives the value (default: first)
   length        The length of the new variable when it is a text, such as $40 (optional)
   format        The format of the new variable, such as date9 (optional)
   unique        yes: each subject must have at most one record in from=, so that no order is
                 needed. Two records of a subject give an ERROR line that names the subject.
                 (default: no)
   new           The name of the new variable (required)
   debug         yes: keep the work data sets _pick_* (default: no)
*/
