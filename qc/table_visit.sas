/* Sapling SAS lab | Check %table_visit | 1.11.0
   Value and change by visit, the change after baseline only

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   AVAL: Placebo Baseline n 2 mean 125 SD sqrt(50); Week 2 n 2 mean 126.5; Drug A & B
   Baseline n 3 mean 425/3 SD sqrt(175/3); Week 2 n 2 (S07 missing) mean 138 SD
   sqrt(128). CHG (post): Placebo Week 2 n 2 mean 1.5 SD sqrt(24.5); Drug A & B Week 2
   mean -7 SD sqrt(18); no row of Baseline (its CHG 0 is not after baseline).
   Basis
   Hand calculation.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_visit.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/table_visit.sas
*/
%INCLUDE "_checks.sas";
%qc_open(table_visit)

/* Systolic blood pressure by visit: baseline (ABLFL Y, CHG 0) and Week 2; S07 has no value at Week 2 */
DATA qc_tb_vs;
  LENGTH usubjid $8 trt $16 paramcd $8 avisit $10 ablfl $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn paramcd $ avisit $ avisitn ablfl $ aval chg;
DATALINES4;
S01|Placebo|1|SBP|Baseline|0|Y|120|0
S01|Placebo|1|SBP|Week 2|2||125|5
S02|Placebo|1|SBP|Baseline|0|Y|130|0
S02|Placebo|1|SBP|Week 2|2||128|-2
S05|Drug A & B|2|SBP|Baseline|0|Y|140|0
S05|Drug A & B|2|SBP|Week 2|2||130|-10
S06|Drug A & B|2|SBP|Baseline|0|Y|150|0
S06|Drug A & B|2|SBP|Week 2|2||146|-4
S07|Drug A & B|2|SBP|Baseline|0|Y|135|0
S07|Drug A & B|2|SBP|Week 2|2|||
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%table_visit(data=qc_tb_vs, vars=aval chg, by=trt, order=trtn, keep=avisitn, post=chg, name=tv)
%qc_num(data=tv_aval, where=%STR(trt = 'Placebo' and avisit = 'Baseline' and stat = 'mean'), expect=125)
%qc_num(data=tv_aval, where=%STR(trt = 'Placebo' and avisit = 'Baseline' and stat = 'sd'), expect=SQRT(50))
%qc_num(data=tv_aval, where=%STR(trt = 'Placebo' and avisit = 'Week 2' and stat = 'mean'), expect=126.5)
%qc_num(data=tv_aval, where=%NRSTR(trt = 'Drug A & B' and avisit = 'Baseline' and stat = 'mean'), expect=425 / 3)
%qc_num(data=tv_aval, where=%NRSTR(trt = 'Drug A & B' and avisit = 'Baseline' and stat = 'sd'), expect=SQRT(175 / 3))
%qc_num(data=tv_aval, where=%NRSTR(trt = 'Drug A & B' and avisit = 'Week 2' and stat = 'n'), expect=2)
%qc_num(data=tv_aval, where=%NRSTR(trt = 'Drug A & B' and avisit = 'Week 2' and stat = 'sd'), expect=SQRT(128))
%qc_num(data=tv_chg, where=%STR(trt = 'Placebo' and avisit = 'Week 2' and stat = 'mean'), expect=1.5)
%qc_num(data=tv_chg, where=%STR(trt = 'Placebo' and avisit = 'Week 2' and stat = 'sd'), expect=SQRT(24.5))
%qc_num(data=tv_chg, where=%NRSTR(trt = 'Drug A & B' and avisit = 'Week 2' and stat = 'mean'), expect=-7)
%qc_num(data=tv_chg, where=%NRSTR(trt = 'Drug A & B' and avisit = 'Week 2' and stat = 'sd'), expect=SQRT(18))
%qc_nobs(data=tv_chg, where=%STR(avisit = 'Baseline'), expect=0)

%qc_report(table_visit, 12)
