/* PROGRAM   merge_subject.sas
   book      Sapling SAS macros: play with %merge_subject
   purpose   Copies variables from a data set with one row per subject to every row of that subject,
             matched by USUBJID. Use %pick when the other data set has more rows per subject and one
             of them gives the value. The rows of data= keep their order. A subject that from= does
             not have gets missing values. The macro stops with an ERROR when from= has two rows of
             one subject, or when a variable of vars= is not in from=.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/merge_subject/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %merge_subject */
* Copies the time to event records with four variables of their own.;
DATA tt;
  SET adtte;
  KEEP usubjid paramcd aval cnsr;
RUN;
* Adds the age group, the race and the planned treatment of adsl by USUBJID, two of them renamed.;
%merge_subject(
     data = tt
   , from = adsl
   , vars = agegr1 race trtp=trt01p trtpn=trt01pn
 )

/* Try it: change the call of %merge_subject above and run the program again. Its parameters:

   data          The data set to change in place, such as adsl or adae (required)
   from          The data set to copy from: one row per subject, with USUBJID (required)
   vars          The variables to copy, separated by blanks. new=old copies the variable old under
                 the name new (vars = trtsdt trt01a=arm) (required)
   debug         yes: keep the work data sets _merge_subject_* (default: no)
*/
