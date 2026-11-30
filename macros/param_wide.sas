/* PROGRAM   param_wide.sas
   book      Sapling SAS macros: play with %param_wide
   purpose   Returns the values of several parameters side by side: one record per group, with the
             variables of each parameter. The variables of each parameter are named <PARAMCD>_<VAR>,
             such as SYSBP_AVAL. Only a group that has a record of every parameter of params= gets a
             record. Two records of one parameter in a group give an ERROR line that names the
             group. A code of params= with no record stops the macro with an ERROR.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/param_wide/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %param_wide */
* Puts the value and the change of SYSBP and DIABP side by side: one row per subject and visit.;
%param_wide(
     data   = advs
   , where  = (anl01fl = 'Y')
   , params = sysbp diabp
   , vars   = aval chg
   , by     = usubjid avisitn
   , out    = bp_wide
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=bp_wide (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %param_wide above and run the program again. Its parameters:

   data          The input data set, with PARAMCD and the BY variables, such as advs (required)
   where         The records to read: a condition in parentheses, such as where = (anl01fl = 'Y')
                 (optional)
   params        The parameter codes, separated by blanks (params = sysbp diabp). They are compared
                 with PARAMCD in upper case. (required)
   vars          The variables to keep of each parameter, separated by blanks (vars = aval chg)
                 (required)
   by            The groups: variables separated by blanks, such as the subject and the visit (by =
                 usubjid avisitn) (required)
   out           The name of the data set it writes (required)
   debug         yes: keep the work data sets _param_wide_* (default: no)
*/
