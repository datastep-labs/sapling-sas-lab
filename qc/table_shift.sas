/* Sapling SAS lab | Check %table_shift | 1.11.0
   The pairs of categories with planned levels and a Total

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Placebo (N 3): NORMAL/HIGH 1 (33.3%), NORMAL/NORMAL 1, LOW/NORMAL 1, LOW/LOW 0
   (planned, no subject). Drug A & B (N 2): HIGH/HIGH 1 (50%), NORMAL/LOW 1 (50%),
   HIGH/LOW 0. Total (N 5): NORMAL/HIGH 1 (20%). 9 planned pairs in each of the 3 groups.
   Basis
   Hand count.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_shift.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/table_shift.sas
*/
%INCLUDE "_checks.sas";
%qc_open(table_shift)

/* Range categories at baseline and after it (ALT): Placebo S01 NORMAL to HIGH, S02 NORMAL to NORMAL, S03 LOW to NORMAL; Drug A & B S05 HIGH to HIGH, S06 NORMAL to LOW */
DATA qc_tb_lb;
  LENGTH usubjid $8 trt $16 paramcd $8 bnrind $8 anrind $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn paramcd $ bnrind $ anrind $;
DATALINES4;
S01|Placebo|1|ALT|NORMAL|HIGH
S02|Placebo|1|ALT|NORMAL|NORMAL
S03|Placebo|1|ALT|LOW|NORMAL
S05|Drug A & B|2|ALT|HIGH|HIGH
S06|Drug A & B|2|ALT|NORMAL|LOW
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%table_shift(data=qc_tb_lb, var=bnrind anrind, within=paramcd, by=trt, order=trtn, levels='LOW' 'NORMAL' 'HIGH', total=yes, name=tsh)
%qc_num(data=tsh_shift, where=%STR(trt = 'Placebo' and bnrind = 'NORMAL' and anrind = 'HIGH' and stat = 'n'), expect=1)
%qc_num(data=tsh_shift, where=%STR(trt = 'Placebo' and bnrind = 'NORMAL' and anrind = 'HIGH' and stat = 'pct'), expect=100 / 3)
%qc_num(data=tsh_shift, where=%STR(trt = 'Placebo' and bnrind = 'LOW' and anrind = 'LOW' and stat = 'n'), expect=0)
%qc_num(data=tsh_shift, where=%NRSTR(trt = 'Drug A & B' and bnrind = 'HIGH' and anrind = 'HIGH' and stat = 'pct'), expect=50)
%qc_num(data=tsh_shift, where=%NRSTR(trt = 'Drug A & B' and bnrind = 'HIGH' and anrind = 'LOW' and stat = 'n'), expect=0)
%qc_num(data=tsh_shift, where=%STR(trt = 'Total' and bnrind = 'NORMAL' and anrind = 'HIGH' and stat = 'pct'), expect=20)
%qc_nobs(data=tsh_shift, where=%STR(stat = 'n'), expect=27)

%qc_report(table_shift, 7)
