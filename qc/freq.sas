/* Sapling SAS lab | Check %freq | 1.11.0
   Subjects and percent of sex by group, a group without a category

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   A (N 4): F 3 (75.0%), M 1 (25.0%); B (N 3): F 1 (33.3%), M 2 (66.7%); C (N 1): F 1
   (100.0%), M 0 (0.0%). 3 groups x 2 categories x 2 statistics = 12 rows.
   Basis
   Hand count.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/freq.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/freq.sas
*/
%INCLUDE "_checks.sas";
%qc_open(freq)

/* Subjects: A S01 F, S02 M, S03 F, S04 F; B S05 M, S06 M, S07 F; C S08 F */
DATA qc_fsl;
  LENGTH usubjid $8 trt $1 sex $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn sex $;
DATALINES4;
S01|A|1|F
S02|A|1|M
S03|A|1|F
S04|A|1|F
S05|B|2|M
S06|B|2|M
S07|B|2|F
S08|C|3|F
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%freq(data=qc_fsl, var=sex, by=trt, out=o)
%qc_nobs(data=o, expect=12)
%qc_num(data=o, where=%STR(trt = 'A' and sex = 'F' and stat = 'n'), expect=3)
%qc_num(data=o, where=%STR(trt = 'A' and sex = 'F' and stat = 'pct'), expect=75)
%qc_num(data=o, where=%STR(trt = 'B' and sex = 'F' and stat = 'pct'), expect=100 / 3)
%qc_num(data=o, where=%STR(trt = 'B' and sex = 'M' and stat = 'n'), expect=2)
%qc_num(data=o, where=%STR(trt = 'C' and sex = 'M' and stat = 'n'), expect=0)
%qc_num(data=o, where=%STR(trt = 'C' and sex = 'M' and stat = 'pct'), expect=0)
%qc_text(data=o, where=%STR(trt = 'A' and sex = 'F' and stat = 'pct'), expect='(75.0%)')
%qc_text(data=o, where=%STR(trt = 'B' and sex = 'F' and stat = 'pct'), expect='(33.3%)')
%qc_text(data=o, where=%STR(trt = 'B' and sex = 'M' and stat = 'pct'), expect='(66.7%)')
%qc_text(data=o, where=%STR(trt = 'C' and sex = 'F' and stat = 'pct'), expect='(100.0%)')

%qc_report(freq, 11)
