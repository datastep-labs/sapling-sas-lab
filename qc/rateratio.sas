/* Sapling SAS lab | Check %rateratio | 1.11.0
   The Poisson rate ratio of crude rates, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   B vs A: irr = (15/3.5)/(6/4.5) = 3.2142857; se of log irr = sqrt(1/15 + 1/6); limits
   irr exp(-/+ z se); Wald p = 2(1 - Phi(|log irr|/se)). Iterative: 1E-6 relative.
   Basis
   Hand calculation (the Poisson model with one binary factor and an offset is saturated
   in the group rates).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/rateratio.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/rateratio.sas
*/
%INCLUDE "_checks.sas";
%qc_open(rateratio)

/* Counts with exposure in days: A 2 0 3 1 in 1, 0.5, 2, 1 years (6 in 4.5); B 5 4 6 in 1, 1, 1.5 years (15 in 3.5) */
DATA qc_m_pois;
  LENGTH usubjid $8 trt $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn dur cnt;
DATALINES4;
Q1|A|1|365.25|2
Q2|A|1|182.625|0
Q3|A|1|730.5|3
Q4|A|1|365.25|1
Q5|B|2|365.25|5
Q6|B|2|365.25|4
Q7|B|2|547.875|6
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%rateratio(data=qc_m_pois, var=cnt, by=trt, exposure=dur / 365.25, order=trtn, out=o)
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'irr'), expect=(15 / 3.5) / (6 / 4.5), tol=1E-6)
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'lcl'), expect=(15 / 3.5) / (6 / 4.5) * EXP(-PROBIT(0.975) * SQRT(1 / 15 + 1 / 6)), tol=1E-6)
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'ucl'), expect=(15 / 3.5) / (6 / 4.5) * EXP(PROBIT(0.975) * SQRT(1 / 15 + 1 / 6)), tol=1E-6)
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'pval'), expect=2 * (1 - PROBNORM(LOG((15 / 3.5) / (6 / 4.5)) / SQRT(1 / 15 + 1 / 6))), tol=1E-6)

%qc_report(rateratio, 4)
