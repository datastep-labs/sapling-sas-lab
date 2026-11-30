/* PROGRAM   locf.sas
   book      Sapling SAS macros: play with %locf
   purpose   Adds last-observation-carried-forward records (DTYPE = 'LOCF') to the analysis windows
             in which a group has no analysed record. Use %windows first: it gives each record the
             AVISITN of its window. The rule: - An analysed record has flag= equal to 'Y' and a
             window after baseline. - For each window, from the second window after baseline on,
             that has no analysed record of the group, the macro copies the last analysed record
             before it and moves the copy to that window. - Baseline is not carried forward, and the
             first window after baseline is not filled. The new records get the window variables of
             their window and DTYPE = 'LOCF'; the other records get a blank DTYPE.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/locf/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %locf */
* Copies the systolic records of the analysis visits.;
DATA vs;
  SET advs;
  WHERE paramcd = 'SYSBP' AND avisitn IN (0 4 12 24);
RUN;
* Carries the last value forward into a visit without a value: DTYPE is LOCF on the new records.;
%locf(
     data    = vs
   , windows = 0  "Baseline" .   1   1   "<=1"
             # 4  "Week 4"   2   42  28  "2-42"
             # 12 "Week 12"  43  126 84  "43-126"
             # 24 "Week 24"  127 210 168 "127-210"
   , where   = (paramcd = 'SYSBP')
   , length  = $7
 )

/* Try it: change the call of %locf above and run the program again. Its parameters:

   data          The data set to change in place, such as advs: the new records are added to it
                 (required)
   windows       The windows, in the form of windows= of %windows: baseline first, then one window
                 or more after it (required)
   where         The records to carry forward: a condition in parentheses, such as where = (paramcd
                 = 'SYSBP'). When not given, all analysed records count. (optional)
   by            The groups, each carried forward by itself: variables separated by blanks (default:
                 USUBJID PARAMCD)
   flag          The flag of the analysed records: a character variable that is 'Y' on them
                 (default: ANL01FL)
   day           The numeric variable of the study day: it gives AWTDIFF of a new record (default:
                 ADY)
   length        The length of DTYPE, such as $8 (default: $8)
   debug         yes: keep the work data sets _locf_* (default: no)
*/
