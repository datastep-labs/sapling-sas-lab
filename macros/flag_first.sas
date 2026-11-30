/* PROGRAM   flag_first.sas
   book      Sapling SAS macros: play with %flag_first
   purpose   Flags the first or last record of each group, among the records that meet a condition,
             with Y. Use %pick to copy the value of such a record to a subject. Use %flag_if_any to
             flag the subjects that have any record that meets a condition. The records of a group
             are sorted by order=. A missing sort key sorts last. Records with equal keys keep their
             order. The other records get a blank flag. The rows of data= keep their order.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/flag_first/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %flag_first */
* Copies the systolic records.;
DATA vs;
  SET advs;
  WHERE paramcd = 'SYSBP';
RUN;
* Flags in ANL02FL the first record of each subject, parameter and visit by day and time point.;
%flag_first(
     data  = vs
   , where = (NOT MISSING(avisitn) AND NOT MISSING(aval))
   , by    = usubjid paramcd avisitn
   , order = ady atptn vsseq
   , new   = anl02fl
 )

/* Try it: change the call of %flag_first above and run the program again. Its parameters:

   data          The data set to change in place, such as advs (required)
   where         The records that can be flagged: a condition in parentheses, such as where =
                 (anl01fl = 'Y'). When not given, all records can be flagged. (optional)
   by            The groups: variables separated by blanks (by = usubjid paramcd) (required)
   order         The sort keys within a group: variables separated by blanks; write descending
                 before a key as in a BY statement (order = descending adt) (required)
   which         first or last: the record of the group that gets the flag (default: first)
   new           The name of the flag variable to make (required)
   debug         yes: keep the work data sets _flag_first_* (default: no)
*/
