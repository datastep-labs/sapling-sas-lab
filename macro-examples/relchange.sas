/* PROGRAM   relchange.sas
   book      Sapling SAS macros: play with %relchange
   purpose   Returns new records with the change from the record before, relative to the normal
             range, flagged in ANRIND. Each new record compares a value with the value of the record
             before it in its group (by=, sorted by order=): the change is divided by half the width
             of the normal range, so 1 is a change as large as half the range, and limit=1 flags a
             change larger than half the normal range as abnormal. For each record read, the new
             record has: - PARAMCD: prefix= before the code of the record - AVAL: (value - the value
             of the record before) / ((upper limit - lower limit) / 2), rounded to digits= decimals
             - ANRIND: H when AVAL is above limit=, L when it is below -limit=, N between, blank
             when AVAL is missing AVAL is missing on the first record of a group, on a record with
             no AVISITN, and when a value or a limit is missing or the upper limit is not above the
             lower one. For the change from baseline (CHG = AVAL - BASE), use %baseline and a DATA
             step.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/relchange/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %relchange */
* Adds a record per value: its change from the record before, relative to half the normal range.;
%relchange(
     data  = adlb
   , where = (paramcd = 'ALT' AND MISSING(dtype))
   , value = lbstresn
   , lo    = anrlo
   , hi    = anrhi
   , out   = alt_rel
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=alt_rel (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %relchange above and run the program again. Its parameters:

   data          The input data set, such as adlb; it is not changed (required)
   where         The records to read: a condition in parentheses, such as where = (paramcd = 'ALT').
                 The record before is one of these records. (optional)
   value         The numeric variable of the measured value, such as lbstresn (required)
   by            The groups: variables separated by blanks. The first record of a group has no
                 record before. (default: USUBJID PARAMCD)
   lo            The numeric variable of the lower limit of the normal range (default: A1LO)
   hi            The numeric variable of the upper limit of the normal range (default: A1HI)
   order         The variables that sort the records of a group and so give the record before,
                 separated by blanks. A missing value sorts first. (default: VISITNUM ADT LBSEQ)
   prefix        The text put before PARAMCD in the new records, without quotes (default: _)
   digits        The number of decimals of AVAL (default: 1)
   limit         The limit of ANRIND, in half ranges: H above limit=, L below -limit=. The value 1
                 is half the normal range. (default: 1)
   reset         The variables that are set missing on the new records, separated by blanks; a
                 variable that data= does not have is skipped (default: BASE CHG BNRIND R2A1LO
                 R2A1HI BR2A1LO BR2A1HI)
   out           The name of the data set of the new records (required)
   debug         yes: keep the work data sets _relchange_* (default: no)
*/
