/* PROGRAM   windows.sas
   book      Sapling SAS macros: play with %windows
   purpose   Puts each record into its analysis window by its study day, and gives it AVISIT,
             AVISITN and the window variables. Use %visits when the analysis visit comes from the
             visit name of the record, not from its study day. The macro writes these variables: -
             AVISIT and AVISITN: the analysis visit of the window - AWLO, AWHI and AWTARGET: the
             first day, the last day and the target day of the window - AWRANGE: the window as a
             text; AWU: DAYS - AWTDIFF: the distance of the study day to the target day A record
             takes the first window, in the order of windows=, that holds its day. A record with no
             window, or a missing day, gets missing values only when data= does not have these
             variables yet. When data= has them already (an AVISIT from an earlier step), a record
             in no window keeps its old AVISIT, AVISITN and window values: drop them before the call
             when such a record must have none.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/windows/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %windows */
* Copies the systolic records with only the variables the windows need: no old AVISIT or AVISITN.;
DATA vs;
  SET advs;
  WHERE paramcd = 'SYSBP';
  KEEP usubjid paramcd param adt ady aval vsseq;
RUN;
* Puts each record in the window of its study day, with the limits, the target and the distance.;
%windows(
     data    = vs
   , windows = 0  "Baseline" .   1   1   "<=1"
             # 4  "Week 4"   2   42  28  "2-42"
             # 12 "Week 12"  43  126 84  "43-126"
             # 24 "Week 24"  127 210 168 "127-210"
   , day     = ady
 )

/* Try it: change the call of %windows above and run the program again. Its parameters:

   data          The data set to change in place, such as advs (required)
   windows       The windows in the order of AVISITN, separated by #. Each window is AVISITN
                 "AVISIT" AWLO AWHI AWTARGET "AWRANGE"; a period for AWLO or AWHI is a limit that is
                 open (# 4 "Week 4" 2 42 28 "2-42"). (required)
   day           The numeric variable of the study day (default: ADY)
*/
