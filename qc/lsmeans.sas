/* Sapling SAS lab | Check %lsmeans | 1.11.0
   The LS means and differences of a one-way layout, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   The LS means are the group means P 4, L 6, H 12 (P5 without y is left out). SSW = 20 +
   8 + 40 = 68 with 12 - 3 = 9 df, MSE = 68/9. lsmean_se = sqrt(MSE/n): P sqrt(68/36), L
   sqrt(68/27), H sqrt(68/45). Pairs in the order P L H: L-P 2, se sqrt(MSE(1/3+1/4));
   H-P 8, se sqrt(MSE(1/5+1/4)); H-L 6, se sqrt(MSE(1/5+1/3)); limits diff -/+ t(0.975,
   9) se; pval 2(1 - F_t9(|diff|/se)). 3 x 2 + 3 x 5 = 21 rows.
   Basis
   Hand calculation (one-way analysis of variance); the t distribution of the SAS
   functions PROBT and TINV and R's pt and qt.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/lsmeans.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/lsmeans.sas
*/
%INCLUDE "_checks.sas";
%qc_open(lsmeans)

/* One record per subject: P (y 1 3 5 7, one missing), L (4 6 8), H (8 10 12 14 16); covariate x, site S1/S2, subgroup sg X/Y; arm holds a blank, a hyphen and parentheses */
DATA qc_m_lin;
  LENGTH usubjid $8 trt $1 arm $20 site $2 sg $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn arm $ y x site $ sg $;
DATALINES4;
P1|P|1|Placebo|1|2|S1|X
P2|P|1|Placebo|3|1|S2|Y
P3|P|1|Placebo|5|4|S1|X
P4|P|1|Placebo|7|3|S2|Y
P5|P|1|Placebo||3|S1|X
L1|L|2|Low-dose|4|1|S1|X
L2|L|2|Low-dose|6|3|S2|Y
L3|L|2|Low-dose|8|2|S1|X
H1|H|3|High dose (10 mg)|8|5|S1|X
H2|H|3|High dose (10 mg)|10|2|S2|Y
H3|H|3|High dose (10 mg)|12|4|S1|X
H4|H|3|High dose (10 mg)|14|1|S2|Y
H5|H|3|High dose (10 mg)|16|3|S1|X
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%lsmeans(data=qc_m_lin, var=y, by=trt, pairs=all, order=trtn, stats=lsmean="XX.X" lsmean_se="XX.XX" diff="XX.X" diff_se="XX.XX" lcl="XX.X" ucl="XX.X" pval="X.XXX", out=o)
%qc_nobs(data=o, expect=21)
%qc_num(data=o, where=%STR(trt = 'P' and stat = 'lsmean'), expect=4)
%qc_num(data=o, where=%STR(trt = 'H' and stat = 'lsmean'), expect=12)
%qc_num(data=o, where=%STR(trt = 'P' and stat = 'lsmean_se'), expect=SQRT(68 / 9 / 4))
%qc_num(data=o, where=%STR(trt = 'L' and stat = 'lsmean_se'), expect=SQRT(68 / 9 / 3))
%qc_num(data=o, where=%STR(trt = 'L' and versus = 'P' and stat = 'diff'), expect=2)
%qc_num(data=o, where=%STR(trt = 'L' and versus = 'P' and stat = 'diff_se'), expect=SQRT(68 / 9 * (1 / 3 + 1 / 4)))
%qc_num(data=o, where=%STR(trt = 'L' and versus = 'P' and stat = 'lcl'), expect=2 - TINV(0.975, 9) * SQRT(68 / 9 * (1 / 3 + 1 / 4)))
%qc_num(data=o, where=%STR(trt = 'L' and versus = 'P' and stat = 'ucl'), expect=2 + TINV(0.975, 9) * SQRT(68 / 9 * (1 / 3 + 1 / 4)))
%qc_num(data=o, where=%STR(trt = 'L' and versus = 'P' and stat = 'pval'), expect=2 * (1 - PROBT(2 / SQRT(68 / 9 * (1 / 3 + 1 / 4)), 9)))
%qc_num(data=o, where=%STR(trt = 'H' and versus = 'P' and stat = 'diff'), expect=8)
%qc_num(data=o, where=%STR(trt = 'H' and versus = 'P' and stat = 'pval'), expect=2 * (1 - PROBT(8 / SQRT(68 / 9 * (1 / 5 + 1 / 4)), 9)))
%qc_num(data=o, where=%STR(trt = 'H' and versus = 'L' and stat = 'diff'), expect=6)
%qc_num(data=o, where=%STR(trt = 'H' and versus = 'L' and stat = 'diff_se'), expect=SQRT(68 / 9 * (1 / 5 + 1 / 3)))

%qc_report(lsmeans, 14)
