/* Sapling SAS lab | Check %table_response | 1.11.0
   Responders with the Clopper-Pearson interval and the risk difference (Wald)

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Placebo 3/10 = 30%, exact limits 100*Beta(0.025; 3, 8) = 6.67 and 100*Beta(0.975; 4,
   7) = 65.25; Drug A & B 6/10 = 60%, 100*Beta(0.025; 6, 5) = 26.24 and 100*Beta(0.975;
   7, 4) = 87.84. Risk difference Drug A & B - Placebo = 0.3, Wald SE sqrt(0.6*0.4/10 +
   0.3*0.7/10) = sqrt(0.045), limits 0.3 -/+ 1.959964*sqrt(0.045); Pearson chi-square
   20/11 on 1 df, p = 0.1775.
   Basis
   Hand calculation; the beta quantiles of the exact interval (SAS BETAINV, R qbeta) and
   the normal and chi-square distributions written in the test.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/table_response.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/table_response.sas
*/
%INCLUDE "_checks.sas";
%qc_open(table_response)

/* Responders: Placebo P01 to P10 (3 Y), Drug A & B D01 to D10 (6 Y), a covariate BASE */
DATA qc_tb_rs;
  LENGTH usubjid $8 trt $16 resp $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ trtn resp $ base;
DATALINES4;
P01|Placebo|1|Y|5
P02|Placebo|1|Y|8
P03|Placebo|1|Y|3
P04|Placebo|1|N|6
P05|Placebo|1|N|9
P06|Placebo|1|N|2
P07|Placebo|1|N|7
P08|Placebo|1|N|4
P09|Placebo|1|N|10
P10|Placebo|1|N|1
D01|Drug A & B|2|Y|6
D02|Drug A & B|2|Y|2
D03|Drug A & B|2|Y|9
D04|Drug A & B|2|Y|4
D05|Drug A & B|2|Y|8
D06|Drug A & B|2|Y|3
D07|Drug A & B|2|N|10
D08|Drug A & B|2|N|1
D09|Drug A & B|2|N|7
D10|Drug A & B|2|N|5
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%table_response(data=qc_tb_rs, var=resp, by=trt, order=trtn, name=tr)
%qc_num(data=tr_prop, where=%STR(trt = 'Placebo' and resp = 'Y' and stat = 'n'), expect=3)
%qc_num(data=tr_prop, where=%STR(trt = 'Placebo' and resp = 'Y' and stat = 'pct'), expect=30)
%qc_num(data=tr_prop, where=%STR(trt = 'Placebo' and resp = 'Y' and stat = 'lcl'), expect=100 * BETAINV(0.025, 3, 8), tol=1E-7)
%qc_num(data=tr_prop, where=%STR(trt = 'Placebo' and resp = 'Y' and stat = 'ucl'), expect=100 * BETAINV(0.975, 4, 7), tol=1E-7)
%qc_num(data=tr_prop, where=%NRSTR(trt = 'Drug A & B' and resp = 'Y' and stat = 'pct'), expect=60)
%qc_num(data=tr_prop, where=%NRSTR(trt = 'Drug A & B' and resp = 'Y' and stat = 'lcl'), expect=100 * BETAINV(0.025, 6, 5), tol=1E-7)
%qc_num(data=tr_prop, where=%NRSTR(trt = 'Drug A & B' and resp = 'Y' and stat = 'ucl'), expect=100 * BETAINV(0.975, 7, 4), tol=1E-7)
%qc_num(data=tr_rd, where=%NRSTR(trt = 'Drug A & B' and versus = 'Placebo' and stat = 'rd'), expect=0.3)
%qc_num(data=tr_rd, where=%NRSTR(trt = 'Drug A & B' and versus = 'Placebo' and stat = 'lcl'), expect=0.3 - PROBIT(0.975) * SQRT(0.045))
%qc_num(data=tr_rd, where=%NRSTR(trt = 'Drug A & B' and versus = 'Placebo' and stat = 'ucl'), expect=0.3 + PROBIT(0.975) * SQRT(0.045))
%qc_num(data=tr_rd, where=%NRSTR(trt = 'Drug A & B' and versus = 'Placebo' and stat = 'pval'), expect=1 - PROBCHI(20 / 11, 1))

%qc_report(table_response, 11)
