/* Sapling SAS lab | Check %table_model | 1.11.0
   ANCOVA at Week 2 by hand, with the descriptive blocks of at=

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Week 2: Placebo base 10 12 14 16 (mean 13), chg 2 1 4 3 (mean 2.5); Drug A & B base 11
   13 15 17 (mean 14), chg -2 -4 -1 -3 (mean -2.5). Within-group Sxx 20 and 20, Sxy 6 and
   0: slope 6/40 = 0.15. Mean base of all 8 = 13.5. LS means: Placebo 2.5 + 0.15*0.5 =
   2.575, Drug A & B -2.5 - 0.15*0.5 = -2.575; difference Drug A & B - Placebo = -5.15.
   SSE = 10 - 0.15*6 = 9.1 on 5 df, MSE 1.82; SE of the difference sqrt(1.82*(1/4 + 1/4 +
   1/40)) = sqrt(0.9555); limits -5.15 -/+ t(0.975, 5)*SE; p = 2*(1 - T5(5.15/SE)).
   Descriptive blocks at Week 2 only: chg n 4 per group, base mean 13 and 14.
   Basis
   Hand calculation (the ANCOVA formulas of a one-way layout with one covariate).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_model.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/table_model.sas
*/
%INCLUDE "_checks.sas";
%qc_open(table_model)

/* Change from baseline at Week 1 and Week 2: Placebo base 10 12 14 16 (Week 2 chg 2 1 4 3), Drug A & B base 11 13 15 17 (Week 2 chg -2 -4 -1 -3) */
DATA qc_tb_md;
  LENGTH usubjid $8 trt $16 avisit $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn avisit $ avisitn base aval chg;
DATALINES4;
P1|Placebo|1|Week 1|1|10|11|1
P1|Placebo|1|Week 2|2|10|12|2
P2|Placebo|1|Week 1|1|12|12|0
P2|Placebo|1|Week 2|2|12|13|1
P3|Placebo|1|Week 1|1|14|16|2
P3|Placebo|1|Week 2|2|14|18|4
P4|Placebo|1|Week 1|1|16|17|1
P4|Placebo|1|Week 2|2|16|19|3
D1|Drug A & B|2|Week 1|1|11|10|-1
D1|Drug A & B|2|Week 2|2|11|9|-2
D2|Drug A & B|2|Week 1|1|13|11|-2
D2|Drug A & B|2|Week 2|2|13|9|-4
D3|Drug A & B|2|Week 1|1|15|15|0
D3|Drug A & B|2|Week 2|2|15|14|-1
D4|Drug A & B|2|Week 1|1|17|16|-1
D4|Drug A & B|2|Week 2|2|17|14|-3
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%table_model(data=qc_tb_md, var=chg, covars=base, by=trt, at="Week 2", order=trtn, describe=base chg, name=tm)
%qc_num(data=tm_ancova, where=%STR(trt = 'Placebo' and stat = 'lsmean'), expect=2.575, tol=1E-8)
%qc_num(data=tm_ancova, where=%NRSTR(trt = 'Drug A & B' and stat = 'lsmean'), expect=-2.575, tol=1E-8)
%qc_num(data=tm_ancova, where=%NRSTR(trt = 'Drug A & B' and versus = 'Placebo' and stat = 'diff'), expect=-5.15, tol=1E-8)
%qc_num(data=tm_ancova, where=%NRSTR(trt = 'Drug A & B' and versus = 'Placebo' and stat = 'diff_se'), expect=SQRT(1.82 * 0.525), tol=1E-8)
%qc_num(data=tm_ancova, where=%NRSTR(trt = 'Drug A & B' and versus = 'Placebo' and stat = 'lcl'), expect=-5.15 - TINV(0.975, 5) * SQRT(1.82 * 0.525), tol=1E-8)
%qc_num(data=tm_ancova, where=%NRSTR(trt = 'Drug A & B' and versus = 'Placebo' and stat = 'pval'), expect=2 * (1 - PROBT(5.15 / SQRT(1.82 * 0.525), 5)), tol=1E-8)
%qc_num(data=tm_chg, where=%STR(trt = 'Placebo' and stat = 'n'), expect=4)
%qc_num(data=tm_chg, where=%STR(trt = 'Placebo' and stat = 'mean'), expect=2.5)
%qc_num(data=tm_base, where=%NRSTR(trt = 'Drug A & B' and stat = 'mean'), expect=14)

%qc_report(table_model, 9)
