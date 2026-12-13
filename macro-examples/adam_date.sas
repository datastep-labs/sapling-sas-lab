/* PROGRAM   adam_date.sas
   book      Sapling SAS macros: play with %adam_date
   purpose   Derives a numeric analysis date from an ISO 8601 SDTM date or local timestamp. Partial
             dates stay missing unless the caller selects the first or last possible date. Invalid
             dates stop the call. With an anchor, the anchor is day 1 and the preceding day is -1.
   how       run it (F4), change a parameter of the call and run it again; the parameters are
             at the end. The program needs no other program.
   reference https://datastep-labs.github.io/sapling-sas/reference/adam_date/
   data      Synthetic records created below. Load Sapling before the call. */

/* the example of %adam_date */
DATA ex_dates;
  aestdtc = '2024-02';
  trtsdt  = '01MAR2024'D;
RUN;
* Use month end for an explicitly specified sensitivity analysis.;
%adam_date(
      data    = work.ex_dates
    , date    = aestdtc
    , anchor  = trtsdt
    , partial = last
    , day     = astdt
    , flagvar = astdtf
    , relday  = astdy
    , out     = ex_dated
 )

/* the result: the first rows (all of them: Libraries view, WORK, double-click) */
PROC PRINT DATA=ex_dated (OBS=20) NOOBS;
RUN;

/* Try it: change the call of %adam_date above and run the program again. Its parameters:

   data          The source data set (required)
   date          Character date column such as aestdtc (required)
   anchor        Numeric reference date such as trtsdt (optional)
   partial       none, first or last for an incomplete date (default: none)
   day           New numeric date column (default: adt)
   flagvar       New imputation flag, M for year and D for month precision (default: adtf)
   relday        New relative day column when anchor= is given (default: ady)
   out           A separate output data set (required)
   debug         yes: keep the work data sets _adam_date_* (default: no)
*/
