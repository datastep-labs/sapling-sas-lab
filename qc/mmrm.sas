/* Sapling SAS lab | Check %mmrm | 1.11.0
   Unstructured covariance, Kenward-Roger, complete balanced data, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   With a saturated model and complete data the LS means are the cell means at W2: P 5, D
   9. The REML variance at W2 is the pooled variance (26 + 30)/(8 - 2) = 56/6 with N - G
   = 6 df: lsmean_se = sqrt(56/6/4); D-P = 4, diff_se = sqrt(56/6 (1/4 + 1/4)), limits 4
   -/+ t(0.975, 6) se, pval 2(1 - F_t6(4/se)). Iterative: to 1E-4 relative.
   Basis
   Hand calculation; docs/sas.md (Kenward-Roger on complete balanced data gives the
   textbook values).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/mmrm.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/mmrm.sas
*/
%INCLUDE "_checks.sas";
%qc_open(mmrm)

/* Repeated measures, complete and balanced: P (P1-P4) and D (D1-D4) at W1, W2, W3; at W2 P 2 4 5 9 (mean 5), D 6 7 10 13 (mean 9) */
DATA qc_m_long;
  LENGTH usubjid $8 trt $1 avisit $2;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn avisit $ avisitn y;
DATALINES4;
P1|P|1|W1|1|1
P1|P|1|W2|2|2
P1|P|1|W3|3|3
P2|P|1|W1|1|2
P2|P|1|W2|2|4
P2|P|1|W3|3|5
P3|P|1|W1|1|4
P3|P|1|W2|2|5
P3|P|1|W3|3|7
P4|P|1|W1|1|5
P4|P|1|W2|2|9
P4|P|1|W3|3|9
D1|D|2|W1|1|3
D1|D|2|W2|2|6
D1|D|2|W3|3|8
D2|D|2|W1|1|5
D2|D|2|W2|2|7
D2|D|2|W3|3|9
D3|D|2|W1|1|6
D3|D|2|W2|2|10
D3|D|2|W3|3|12
D4|D|2|W1|1|8
D4|D|2|W2|2|13
D4|D|2|W3|3|15
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%mmrm(data=qc_m_long, var=y, by=trt, visit=avisit, at="W2", class=avisit, model=trt avisit trt*avisit, type=un, ddfm=kr, pairs=all, order=trtn, stats=lsmean="XX.X" lsmean_se="XX.XX" diff="XX.X" diff_se="XX.XX" lcl="XX.X" ucl="XX.X" pval="X.XXX", out=o)
%qc_num(data=o, where=%STR(trt = 'P' and stat = 'lsmean'), expect=5, tol=1E-4)
%qc_num(data=o, where=%STR(trt = 'D' and stat = 'lsmean'), expect=9, tol=1E-4)
%qc_num(data=o, where=%STR(trt = 'P' and stat = 'lsmean_se'), expect=SQRT(56 / 6 / 4), tol=1E-4)
%qc_num(data=o, where=%STR(trt = 'D' and versus = 'P' and stat = 'diff'), expect=4, tol=1E-4)
%qc_num(data=o, where=%STR(trt = 'D' and versus = 'P' and stat = 'diff_se'), expect=SQRT(56 / 6 / 2), tol=1E-4)
%qc_num(data=o, where=%STR(trt = 'D' and versus = 'P' and stat = 'lcl'), expect=4 - TINV(0.975, 6) * SQRT(56 / 6 / 2), tol=1E-4)
%qc_num(data=o, where=%STR(trt = 'D' and versus = 'P' and stat = 'ucl'), expect=4 + TINV(0.975, 6) * SQRT(56 / 6 / 2), tol=1E-4)
%qc_num(data=o, where=%STR(trt = 'D' and versus = 'P' and stat = 'pval'), expect=2 * (1 - PROBT(4 / SQRT(56 / 6 / 2), 6)), tol=1E-4)

%qc_report(mmrm, 8)
