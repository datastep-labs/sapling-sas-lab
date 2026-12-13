/* Sapling SAS lab | Check %locf | 1.11.0
   The empty windows filled by the last analysed record

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   7 new records DTYPE LOCF (11 + 7 = 18 rows): S1 X Week 4 (aval 12 of Week 2, AWTDIFF
   |14-28| = 14); S1 Y Week 4 and Week 8 (aval 5; not from S1 X); S2 X Week 4 and Week 8
   (22); S4 X Week 8 (44; Week 2 is the first window after baseline: not filled); S5 X
   Week 8 (52; the record of Week 2 is not analysed); S3 (baseline only) nothing. AVISIT
   of S1 X Week 4 is "Week 4". Sorted: the first row of S1 X Week 4 after Week 2.
   Basis
   Hand reading of the windows.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/locf.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/locf.sas
*/
%INCLUDE "_checks.sas";
%qc_open(locf)

/* Analysed records for %locf (windows Baseline <=1, Week 2 2-20, Week 4 21-40, Week 8 41-70): S1 X 0 2 8; S1 Y 2; S2 X 0 2; S3 X 0; S4 X 0 4; S5 X 2 (not analysed) 4 */
DATA qc_a_lo;
  LENGTH usubjid $8 paramcd $8 anl01fl $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ paramcd $ avisitn ady anl01fl $ aval;
DATALINES4;
S1|X|0|1|Y|10
S1|X|2|14|Y|12
S1|X|8|56|Y|15
S1|Y|2|14|Y|5
S2|X|0|1|Y|20
S2|X|2|15|Y|22
S3|X|0|1|Y|30
S4|X|0|1|Y|40
S4|X|4|28|Y|44
S5|X|2|14|N|50
S5|X|4|28|Y|52
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
DATA lo;
  SET qc_a_lo;
RUN;
%locf(data=lo, windows=0 "Baseline" . 1 1 "<=1" # 2 "Week 2" 2 20 14 "2-20" # 4 "Week 4" 21 40 28 "21-40" # 8 "Week 8" 41 70 56 "41-70")
%qc_nobs(data=lo, expect=18)
%qc_nobs(data=lo, where=%STR(dtype = 'LOCF'), expect=7)
%qc_num(data=lo, where=%STR(usubjid = 'S1' and paramcd = 'X' and dtype = 'LOCF'), var=aval, expect=12)
%qc_num(data=lo, where=%STR(usubjid = 'S1' and paramcd = 'X' and dtype = 'LOCF'), var=awtdiff, expect=14)
%qc_text(data=lo, where=%STR(usubjid = 'S1' and paramcd = 'X' and dtype = 'LOCF'), var=avisit, expect='Week 4')
%qc_nobs(data=lo, where=%STR(usubjid = 'S1' and paramcd = 'Y' and dtype = 'LOCF'), expect=2)
%qc_nobs(data=lo, where=%STR(usubjid = 'S3' and dtype = 'LOCF'), expect=0)
%qc_nobs(data=lo, where=%STR(usubjid = 'S4' and avisitn = 2), expect=0)
%qc_num(data=lo, where=%STR(usubjid = 'S5' and dtype = 'LOCF'), var=aval, expect=52)
DATA _null_;
  SET lo(FIRSTOBS=3 OBS=3);
  CALL SYMPUTX('row3', CATX(' ', usubjid, paramcd, avisitn, dtype));
RUN;
%qc_value(got=&row3., expect=S1 X 4 LOCF, what=sorted by the groups and AVISITN)

%qc_report(locf, 10)
