/* Sapling SAS lab | Check %logistic | 1.11.0
   The odds ratio of a 2 x 2 table, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   B vs A: OR = (6/2)/(3/7) = 7; se of log OR = sqrt(1/6 + 1/2 + 1/3 + 1/7); limits
   exp(log 7 -/+ z se), z = probit(0.975); Wald p = 2(1 - Phi(log 7 / se)). Iterative:
   1E-6 relative.
   Basis
   Hand calculation (the logistic model with one binary factor is saturated: the odds
   ratio and the Wald se of the 2 x 2 table).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/logistic.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/logistic.sas
*/
%INCLUDE "_checks.sas";
%qc_open(logistic)

/* Responders: A 3 of 10, B 6 of 8, C 1 of 1, D 0 of 5 (resp Y/N; r01 1/0) */
DATA qc_m_resp;
  LENGTH usubjid $8 trt $1 resp $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn resp $ r01;
DATALINES4;
R01|A|1|Y|1
R02|A|1|Y|1
R03|A|1|Y|1
R04|A|1|N|0
R05|A|1|N|0
R06|A|1|N|0
R07|A|1|N|0
R08|A|1|N|0
R09|A|1|N|0
R10|A|1|N|0
R11|B|2|Y|1
R12|B|2|Y|1
R13|B|2|Y|1
R14|B|2|Y|1
R15|B|2|Y|1
R16|B|2|Y|1
R17|B|2|N|0
R18|B|2|N|0
R19|C|3|Y|1
R20|D|4|N|0
R21|D|4|N|0
R22|D|4|N|0
R23|D|4|N|0
R24|D|4|N|0
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%logistic(data=qc_m_resp, where=(trt in ('A', 'B')), var=resp, event="Y", by=trt, order=trtn, out=o)
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'or'), expect=7, tol=1E-6)
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'lcl'), expect=EXP(LOG(7) - PROBIT(0.975) * SQRT(1 / 6 + 1 / 2 + 1 / 3 + 1 / 7)), tol=1E-6)
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'ucl'), expect=EXP(LOG(7) + PROBIT(0.975) * SQRT(1 / 6 + 1 / 2 + 1 / 3 + 1 / 7)), tol=1E-6)
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'pval'), expect=2 * (1 - PROBNORM(LOG(7) / SQRT(1 / 6 + 1 / 2 + 1 / 3 + 1 / 7))), tol=1E-6)

%qc_report(logistic, 4)
