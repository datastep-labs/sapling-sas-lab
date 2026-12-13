/* Sapling SAS lab | Check %table_tte | 1.11.0
   The Kaplan-Meier summary by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Placebo (2 4 4+ 6 8): S(2) 0.8, S(4) 0.6, S(6) 0.3, S(8) 0; median 6 (the first time
   with S <= 0.5); n 5, events 4. Drug A & B (3+ 5 7 9+ 10 12): S(5) 0.8, S(7) 0.6, S(10)
   0.3, S(12) 0; median 10; n 6, events 4.
   Basis
   Hand calculation (the product-limit estimate).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_tte.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/table_tte.sas
*/
%INCLUDE "_checks.sas";
%qc_open(table_tte)

/* Times to event (CNSR 1 censored): Placebo 2 4 4+ 6 8; Drug A & B 3+ 5 7 9+ 10 12 */
DATA qc_tb_tt;
  LENGTH usubjid $8 trt $16;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn aval cnsr;
DATALINES4;
T01|Placebo|1|2|0
T02|Placebo|1|4|0
T03|Placebo|1|4|1
T04|Placebo|1|6|0
T05|Placebo|1|8|0
T06|Drug A & B|2|3|1
T07|Drug A & B|2|5|0
T08|Drug A & B|2|7|0
T09|Drug A & B|2|9|1
T10|Drug A & B|2|10|0
T11|Drug A & B|2|12|0
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%table_tte(data=qc_tb_tt, var=aval, cnsr=cnsr, by=trt, order=trtn, name=tt)
%qc_num(data=tt_km, where=%STR(trt = 'Placebo' and stat = 'n'), expect=5)
%qc_num(data=tt_km, where=%STR(trt = 'Placebo' and stat = 'events'), expect=4)
%qc_num(data=tt_km, where=%STR(trt = 'Placebo' and stat = 'median'), expect=6)
%qc_num(data=tt_km, where=%NRSTR(trt = 'Drug A & B' and stat = 'n'), expect=6)
%qc_num(data=tt_km, where=%NRSTR(trt = 'Drug A & B' and stat = 'events'), expect=4)
%qc_num(data=tt_km, where=%NRSTR(trt = 'Drug A & B' and stat = 'median'), expect=10)
%qc_nobs(data=tt_lr, where=%STR(stat = 'pval'), expect=1)
%qc_nobs(data=tt_cox, where=%NRSTR(trt = 'Drug A & B' and versus = 'Placebo' and stat = 'hr'), expect=1)

%qc_report(table_tte, 8)
