/* PROGRAM   baseline.sas
   book      Sapling SAS macros: play with %baseline
   purpose   Gives every record of a group the value of the group's baseline record, as a new
             variable such as BASE. The macro does not make the change from baseline: CHG = AVAL -
             BASE is a DATA step after %baseline (the how-to guide "Derive analysis visits, the
             baseline and the change from baseline" shows all the steps). The baseline record is the
             one whose flag= variable is 'Y'. A group with no baseline record gets a missing value.
             The rows of data= keep their order. When a group has two baseline records, the log has
             an ERROR line that names the group, and data= is not changed.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/baseline/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %baseline */
* Copies the systolic records.;
DATA vs;
  SET advs;
  WHERE paramcd = 'SYSBP';
RUN;
* Copies the value of the baseline record to BASE on each record of its subject and parameter.;
%baseline(
     data    = vs
   , value   = aval
   , by      = usubjid paramcd
   , replace = yes
   , new     = base
 )

/* Try it: change the call of %baseline above and run the program again. Its parameters:

   data          The data set to change in place, such as advs (required)
   value         The variable whose baseline value is taken, such as aval (required)
   by            The groups, each with one baseline record: variables separated by blanks (by =
                 usubjid paramcd) (required)
   flag          The baseline flag: a character variable that is 'Y' on the baseline record
                 (default: ABLFL)
   replace       yes: data= has the variable new= already; the macro drops it and makes it again,
                 with the type and length of value=. With no, the values are written into the
                 variable new= of data= when it has one (its type, length and label stay). (default:
                 no)
   new           The name of the new variable, such as base (required)
   debug         yes: keep the work data sets _baseline_* (default: no)
*/
