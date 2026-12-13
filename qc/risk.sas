/* Sapling SAS lab | Check %risk | 1.11.0
   The risk difference with Wald limits and the chi-square p-value, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   B vs A: rd = 0.75 - 0.3 = 0.45; se = sqrt(0.75 x 0.25/8 + 0.3 x 0.7/10); limits 0.45
   -/+ z se. Pearson X2 of [[6, 2], [3, 7]] = 18 (42 - 6)^2/(8 x 10 x 9 x 9) = 3.6, pval
   1 - F_chi2,1(3.6). 4 rows.
   Basis
   Hand calculation.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/risk.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/risk.sas
*/
%INCLUDE "_checks.sas";
%qc_open(risk)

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
%risk(data=qc_m_resp, where=(trt in ('A', 'B')), var=resp, event="Y", by=trt, order=trtn, out=o)
%qc_nobs(data=o, expect=4)
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'rd'), expect=0.45)
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'lcl'), expect=0.45 - PROBIT(0.975) * SQRT(0.75 * 0.25 / 8 + 0.3 * 0.7 / 10))
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'ucl'), expect=0.45 + PROBIT(0.975) * SQRT(0.75 * 0.25 / 8 + 0.3 * 0.7 / 10))
%qc_num(data=o, where=%STR(trt = 'B' and versus = 'A' and stat = 'pval'), expect=1 - PROBCHI(3.6, 1))

%qc_report(risk, 5)
