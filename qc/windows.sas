/* Sapling SAS lab | Check %windows | 1.11.0
   The window of each study day, the limits included

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   day -3: Baseline (AVISITN 0, AWLO missing, AWHI 1, AWTARGET 1, AWRANGE "<=1", AWU
   DAYS, AWTDIFF 4); day 1 (upper limit): Baseline, AWTDIFF 0; day 2 (lower limit): Week
   4, AWTDIFF 26; day 42: Week 4, 14; day 43: Week 8, 13; day 70: Week 8, 14.
   Basis
   Hand reading of the windows.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/windows.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/windows.sas
*/
%INCLUDE "_checks.sas";
%qc_open(windows)

/* Study days for %windows: -3, 1 (the upper limit of Baseline), 2 (the lower limit of Week 4), 42, 43, 70, 71 (no window), missing */
DATA qc_a_wi;
  LENGTH usubjid $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ ady row;
DATALINES4;
S1|-3|1
S1|1|2
S1|2|3
S1|42|4
S1|43|5
S1|70|6
S1|71|7
S1||8
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
DATA wi;
  SET qc_a_wi;
RUN;
%windows(data=wi, windows=0 "Baseline" . 1 1 "<=1" # 4 "Week 4" 2 42 28 "2-42" # 8 "Week 8" 43 70 56 "43-70")
%qc_num(data=wi, where=%STR(row = 1), var=avisitn, expect=0)
%qc_text(data=wi, where=%STR(row = 1), var=avisit, expect='Baseline')
%qc_text(data=wi, where=%STR(row = 1), var=awrange, expect='<=1')
%qc_text(data=wi, where=%STR(row = 1), var=awu, expect='DAYS')
%qc_num(data=wi, where=%STR(row = 1), var=awtdiff, expect=4)
%qc_num(data=wi, where=%STR(row = 2), var=avisitn, expect=0)
%qc_num(data=wi, where=%STR(row = 3), var=avisitn, expect=4)
%qc_num(data=wi, where=%STR(row = 3), var=awtdiff, expect=26)
%qc_num(data=wi, where=%STR(row = 4), var=avisitn, expect=4)
%qc_num(data=wi, where=%STR(row = 5), var=avisitn, expect=8)
%qc_num(data=wi, where=%STR(row = 6), var=awtdiff, expect=14)

%qc_report(windows, 11)
