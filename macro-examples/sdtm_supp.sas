/* PROGRAM   sdtm_supp.sas
   book      Sapling SAS macros: play with %sdtm_supp
   purpose   Adds selected character qualifiers from a SUPP domain by study and subject, with an
             optional numeric parent sequence. Requires one parent per key. A missing qualifier
             stays blank. Duplicate or orphan values and name collisions stop the call.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/sdtm_supp/
   data      Synthetic records created below. Load Sapling before the call. */

/* the example of %sdtm_supp */
DATA ex_ae;
  studyid = 'DEMO';
  usubjid = '01';
  aeseq   = 7;
RUN;
DATA ex_supp;
  studyid  = 'DEMO';
  usubjid  = '01';
  rdomain  = 'AE';
  idvar    = 'AESEQ';
  idvarval = '7';
  qnam     = 'REVIEW';
  qval     = 'Y';
RUN;
* Add a supplemental qualifier to its parent event.;
%sdtm_supp(
      data   = work.ex_ae
    , from   = work.ex_supp
    , domain = AE
    , idvar  = aeseq
    , qnam   = review
    , out    = ex_updated
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ex_updated (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %sdtm_supp above and run the program again. Its parameters:

   data          Parent domain such as DM or AE (required)
   from          SUPP data with RDOMAIN, IDVAR, IDVARVAL, QNAM and QVAL (required)
   domain        Parent domain code in RDOMAIN (required)
   idvar         Parent sequence such as aeseq or omit for DM (optional)
   qnam          Space separated QNAM values, each a new column (required)
   out           A separate output data set (required)
   debug         yes: keep the work data sets _sdtm_supp_* (default: no)
*/
