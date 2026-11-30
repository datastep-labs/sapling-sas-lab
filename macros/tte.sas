/* PROGRAM   tte.sas
   book      Sapling SAS macros: play with %tte
   purpose   Returns one time-to-event parameter: for each subject the date of the first event, or
             else of the latest censoring. It writes the records of an ADTTE parameter; %km,
             %logrank and %cox then analyse them. The rule: - An event is a record of events= that
             meets event= and has a date. The first event of a subject is taken; priority= orders
             the events of one date. - When a subject has no event, the latest censoring is taken:
             the latest date of censors= (or of subjects=); on one date, the last record. - AVAL is
             ADT - START + 1, in days. Without end=, every date counts, and a date before START
             becomes START (as admiral does). A subject with no event and no censoring date gets no
             record, and the log has a NOTE with the number of such subjects. With end=, the at-risk
             period runs from START to END: only the events and censorings in it count, and a
             subject with neither is censored at END. An event on the start day counts unless time=
             and start_time= are both there and the event time is before the start time.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/tte/
   data      the example data of the macros (data/): the CDISC pilot study: no result of a study */
%LET spl_root = .;   * the folder of the examples: this folder;
%INCLUDE "_start.sas";

/* the example of %tte */
* Makes TTDE. Log NOTE: 2 subject(s) with no event and no censoring date: no record (no TRTEDT).;
%tte(
     subjects      = adsl
   , events        = adae
   , event         = trtemfl = 'Y' AND aebodsys = 'SKIN AND SUBCUTANEOUS TISSUE DISORDERS'
   , date          = astdt
   , start         = trtsdt
   , censor_date   = trtedt
   , seq           = aeseq
   , censor_desc   = "End of treatment"
   , censor_source = "ADSL"
   , event_desc    = aedecod
   , source        = "ADAE"
   , paramcd       = "TTDE"
   , out           = adttde
 )
* Makes the subjects with the end of week 12 (day 84) and the time of the first dose.;
DATA sl;
  SET adsl;
  wk12dt = trtsdt + 83;
  trtstm = TIMEPART(trtsdtm);
  FORMAT wk12dt DATE9. trtstm TIME5.;
RUN;
* Ends the period at week 12: no event or censoring in it gives CNSR 1 on day 84. All 254 count.;
%tte(
     subjects      = sl
   , events        = adae
   , event         = trtemfl = 'Y' AND aebodsys = 'SKIN AND SUBCUTANEOUS TISSUE DISORDERS'
   , date          = astdt
   , start         = trtsdt
   , end           = wk12dt
   , censor_date   = trtedt
   , seq           = aeseq
   , censor_desc   = "End of treatment"
   , censor_source = "ADSL"
   , end_desc      = "End of week 12"
   , event_desc    = aedecod
   , source        = "ADAE"
   , paramcd       = "TTDE12"
   , out           = adttde12
 )
* Makes the start time of each event, in seconds since midnight.;
DATA ae_times;
  SET adae;
  asttm = TIMEPART(astdtm);
  FORMAT asttm TIME5.;
RUN;
* Adds the times of the start day: all are 00:00, imputed (ATMF H), so the events of day 1 count.;
%tte(
     subjects      = sl
   , events        = ae_times
   , event         = trtemfl = 'Y' AND aebodsys = 'SKIN AND SUBCUTANEOUS TISSUE DISORDERS'
   , date          = astdt
   , time          = asttm
   , start         = trtsdt
   , start_time    = trtstm
   , end           = wk12dt
   , censor_date   = trtedt
   , seq           = aeseq
   , atmf          = asttmf
   , censor_desc   = "End of treatment"
   , censor_source = "ADSL"
   , end_desc      = "End of week 12"
   , event_desc    = aedecod
   , source        = "ADAE"
   , paramcd       = "TTDE12"
   , out           = adttde12t
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=adttde (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %tte above and run the program again. Its parameters:

   subjects      The data set of the subjects, one record per subject (USUBJID), with the start (and
                 the end) of the period. The result keeps its variables, so it must not have ADT,
                 CNSR, AVAL or the other variables the macro makes. (required)
   events        The data set of the records the events come from, such as adae (required)
   censors       The data set of the records of the censorings, with censor_date=. When not given,
                 the censorings come from subjects=. (optional)
   event         The records of events= that are events: a condition, such as event = trtemfl = 'Y'.
                 When not given, every record with a date is an event. (optional)
   date          The date of an event: a numeric date variable of events=. A record with a missing
                 date is no event. (required)
   time          The time of an event: a numeric variable of events=, in seconds since midnight. It
                 decides an event on the start day, and needs end=. (optional)
   priority      The variables of events= that order the events of one date, separated by blanks; a
                 missing value sorts last. When not given, the events of one date keep the order of
                 the data. (optional)
   start         The start of the period and the origin of AVAL: a date variable of subjects=
                 (required)
   start_time    The time of the start: a numeric variable of subjects=, in seconds since midnight.
                 On the start day an event counts unless its time is before this time. It needs
                 end=. (optional)
   end           The end of the at-risk period: a date variable of subjects=. When not given, there
                 is no period and every date counts. (optional)
   censor_date   The date of a censoring: a date variable of censors= (or of subjects=) (optional)
   seq           The variable of events= that gives SRCSEQ of an event, such as aeseq. When not
                 given, SRCSEQ is missing. (optional)
   adtf          The variable of events= that gives ADTF, the imputation flag of the date of an
                 event (optional)
   atmf          The variable of events= that gives ATMF, the imputation flag of the time of an
                 event (optional)
   keep          Other variables of the record taken, separated by blanks: they must be in events=
                 and in censors= both (optional)
   censor_cnsr   CNSR of a censoring: a number, or a numeric variable of censors= (default: 1)
   end_cnsr      CNSR of a subject censored at the end of the period: a number (default: 1)
   censor_desc   EVNTDESC of a censoring: a text in quotes, or a variable of censors= (or of
                 subjects=) (optional)
   censor_source SRCDOM of a censoring from subjects= and of a censoring at the end of the period: a
                 text in quotes, such as "ADSL". SRCVAR is then the name of censor_date= (or of
                 end=). (optional)
   end_desc      EVNTDESC of a subject censored at the end of the period: a text in quotes (default:
                 "End of at-risk period")
   event_desc    EVNTDESC of an event: a text in quotes, or a variable of events=, such as aedecod
                 (optional)
   source        SRCDOM of an event: a text in quotes, such as "ADAE". SRCVAR is then the name of
                 date=. (optional)
   paramcd       PARAMCD of the parameter: a text in quotes, such as "TTDE" (required)
   out           The name of the data set it writes (required)
   debug         yes: keep the work data sets _tte_* (default: no)
*/
