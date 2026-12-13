/* Sapling SAS lab | Check %baseline | 1.11.0
   The baseline value on every record of its group

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   S1 SBP: 118 on its three rows (days -2, 1, 15); S1 DBP: 80 on its two rows; the rows
   in the order of qc_a_bl (row 4 is S1 SBP day 15); 9 rows.
   Basis
   Hand reading of the flags.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/baseline.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/baseline.sas
*/
%INCLUDE "_checks.sas";
%qc_open(baseline)

/* Records for %baseline: S1 SBP baseline 118 (day 1), S1 DBP baseline 80; S2 SBP no baseline record; S3 SBP a baseline record with no value */
DATA qc_a_bl;
  LENGTH usubjid $8 paramcd $8 ablfl $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ paramcd $ ady ablfl $ aval;
DATALINES4;
S1|SBP|-2||120
S1|SBP|1|Y|118
S1|DBP|1|Y|80
S1|SBP|15||110
S1|DBP|15||82
S2|SBP|1||130
S2|SBP|15||125
S3|SBP|1|Y|
S3|SBP|15||140
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
DATA bl;
  SET qc_a_bl;
RUN;
%baseline(data=bl, value=aval, by=usubjid paramcd, new=base)
%qc_nobs(data=bl, expect=9)
%qc_num(data=bl, where=%STR(usubjid = 'S1' and paramcd = 'SBP' and ady = -2), var=base, expect=118)
%qc_num(data=bl, where=%STR(usubjid = 'S1' and paramcd = 'SBP' and ady = 15), var=base, expect=118)
%qc_num(data=bl, where=%STR(usubjid = 'S1' and paramcd = 'DBP' and ady = 15), var=base, expect=80)
DATA _null_;
  SET bl(FIRSTOBS=4 OBS=4);
  CALL SYMPUTX('row4', CATX(' ', usubjid, paramcd, ady));
RUN;
%qc_value(got=&row4., expect=S1 SBP 15, what=the fourth row keeps its place)

%qc_report(baseline, 5)
