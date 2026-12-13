/* Sapling SAS lab | Check %proportion | 1.11.0
   Clopper-Pearson limits, a group with none and a group with all, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   A Y: n 3, pct 30, lcl 100 BETAINV(0.025, 3, 8), ucl 100 BETAINV(0.975, 4, 7). A N: n
   7, pct 70. B Y: pct 75, lcl 100 BETAINV(0.025, 6, 3). C Y (1 of 1): lcl 100 x 0.025 =
   2.5, ucl 100. D Y (0 of 5): n 0, pct 0, lcl 0, ucl 100 (1 - 0.025^(1/5)).
   Basis
   Hand calculation (the exact interval by the beta quantiles, Clopper and Pearson 1934).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/proportion.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/proportion.sas
*/
%INCLUDE "_checks.sas";
%qc_open(proportion)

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
%proportion(data=qc_m_resp, var=resp, by=trt, levels=resp 'Y' 'N', out=o)
%qc_num(data=o, where=%STR(trt = 'A' and resp = 'Y' and stat = 'n'), expect=3)
%qc_num(data=o, where=%STR(trt = 'A' and resp = 'Y' and stat = 'pct'), expect=30)
%qc_num(data=o, where=%STR(trt = 'A' and resp = 'Y' and stat = 'lcl'), expect=100 * BETAINV(0.025, 3, 8))
%qc_num(data=o, where=%STR(trt = 'A' and resp = 'Y' and stat = 'ucl'), expect=100 * BETAINV(0.975, 4, 7))
%qc_num(data=o, where=%STR(trt = 'A' and resp = 'N' and stat = 'pct'), expect=70)
%qc_num(data=o, where=%STR(trt = 'B' and resp = 'Y' and stat = 'lcl'), expect=100 * BETAINV(0.025, 6, 3))
%qc_num(data=o, where=%STR(trt = 'C' and resp = 'Y' and stat = 'lcl'), expect=2.5)
%qc_num(data=o, where=%STR(trt = 'C' and resp = 'Y' and stat = 'ucl'), expect=100)
%qc_num(data=o, where=%STR(trt = 'D' and resp = 'Y' and stat = 'n'), expect=0)
%qc_num(data=o, where=%STR(trt = 'D' and resp = 'Y' and stat = 'lcl'), expect=0)
%qc_num(data=o, where=%STR(trt = 'D' and resp = 'Y' and stat = 'ucl'), expect=100 * (1 - 0.025 ** (1 / 5)))

%qc_report(proportion, 11)
