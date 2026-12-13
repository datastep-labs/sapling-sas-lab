/* Sapling SAS lab | Check %adam_date | 1.11.0
   Retain the local calendar day of a complete timestamp

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Offset does not shift the day. The anchor is day one.
   Basis
   Manual calculation from the synthetic input records.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_date.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/adam_date.sas
*/
%INCLUDE "_checks.sas";
%qc_open(adam_date)

/* Complete, partial and missing local dates, leap year and absent anchor */
DATA qc_demo_dt;
  LENGTH dtc $35;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT id dtc $ ref :YYMMDD10.;
  FORMAT ref DATE9.;
DATALINES4;
1|2024-02-29|2024-03-01
2|2024-03-01T22:30:01.5-07:00|2024-03-01
3|2024-02|2024-03-01
4|2024|2024-03-01
5||2024-03-01
6|2024-03-02|
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%adam_date(data=qc_demo_dt, date=dtc, anchor=ref, out=o)
%qc_nobs(data=o, expect=6)
%qc_num(data=o, where=%STR(id=2), var=adt, expect='01MAR2024'D)
%qc_num(data=o, where=%STR(id=2), var=ady, expect=1)
%qc_num(data=o, where=%STR(id=1), var=ady, expect=-1)

%qc_report(adam_date, 4)
