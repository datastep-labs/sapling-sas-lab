/* Sapling SAS lab | Check %flag_first | 1.11.0
   The first and the last record of each group

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   f1 Y on S1/4 seq 1 (day 26, before seq 3 with the same day), S1/8 seq 5 (day 55;
   missing days last), S2/4 seq 1; f2 Y on S1/4 seq 2 (day 30), S1/8 seq 6 (missing days
   last, seq 6 after seq 4), S2/4 seq 2; three Y each; the rows keep their order.
   Basis
   Hand sort of the keys.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/flag_first.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/flag_first.sas
*/
%INCLUDE "_checks.sas";
%qc_open(flag_first)

/* Records for %flag_first: S1 window 4 days 26 30 26 (a tie), window 8 days . 55 . (missing keys); S2 window 4 day 27 without a value, day 29 */
DATA qc_a_ff;
  LENGTH usubjid $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ avisitn ady aval seq;
DATALINES4;
S1|4|26|10|1
S1|4|30|11|2
S1|4|26|12|3
S1|8||13|4
S1|8|55|14|5
S1|8||15|6
S2|4|27||1
S2|4|29|20|2
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
DATA ff;
  SET qc_a_ff;
RUN;
%flag_first(data=ff, by=usubjid avisitn, order=ady, new=f1)
%flag_first(data=ff, by=usubjid avisitn, order=ady, which=last, new=f2)
%qc_nobs(data=ff, where=%STR(f1 = 'Y'), expect=3)
%qc_nobs(data=ff, where=%STR(f2 = 'Y'), expect=3)
%qc_text(data=ff, where=%STR(usubjid = 'S1' and seq = 1), var=f1, expect='Y')
%qc_text(data=ff, where=%STR(usubjid = 'S1' and seq = 3), var=f1, expect='')
%qc_text(data=ff, where=%STR(usubjid = 'S1' and seq = 5), var=f1, expect='Y')
%qc_text(data=ff, where=%STR(usubjid = 'S1' and seq = 2), var=f2, expect='Y')
%qc_text(data=ff, where=%STR(usubjid = 'S1' and seq = 6), var=f2, expect='Y')
%qc_text(data=ff, where=%STR(usubjid = 'S2' and seq = 2), var=f2, expect='Y')

%qc_report(flag_first, 8)
