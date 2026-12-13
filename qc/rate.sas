/* Sapling SAS lab | Check %rate | 1.11.0
   The rate per 100 patient-years and its exact Poisson limits, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   A: n 2 subjects, exposure 3.5 years, rate 2/3.5 x 100 = 57.142857, lcl CINV(0.025,
   4)/2/3.5 x 100, ucl CINV(0.975, 6)/2/3.5 x 100. B (no event): n 0, exposure 2, rate 0,
   lcl 0, ucl CINV(0.975, 2)/2/2 x 100.
   Basis
   Hand calculation (the exact Poisson interval by the chi-square quantiles, Garwood).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/rate.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/rate.sas
*/
%INCLUDE "_checks.sas";
%qc_open(rate)

/* The subjects of a rate with their exposure in days: A 1, 0.5 and 2 years (3.5); B 1 and 1 year (2) */
DATA qc_m_dn;
  LENGTH usubjid $8 trt $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ dur;
DATALINES4;
E1|A|365.25
E2|A|182.625
E3|A|730.5
E4|B|365.25
E5|B|365.25
;;;;
RUN;

/* The events of a rate: E1 two records, E2 one record (A: 2 subjects, 3 events); B none */
DATA qc_m_ev;
  LENGTH usubjid $8 trt $1 term $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ term $;
DATALINES4;
E1|A|T1
E1|A|T2
E2|A|T1
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%rate(data=qc_m_ev, denom=qc_m_dn, by=trt, exposure=dur / 365.25, out=o)
%qc_num(data=o, where=%STR(trt = 'A' and stat = 'n'), expect=2)
%qc_num(data=o, where=%STR(trt = 'A' and stat = 'exposure'), expect=3.5)
%qc_num(data=o, where=%STR(trt = 'A' and stat = 'rate'), expect=2 / 3.5 * 100)
%qc_num(data=o, where=%STR(trt = 'A' and stat = 'lcl'), expect=CINV(0.025, 4) / 2 / 3.5 * 100)
%qc_num(data=o, where=%STR(trt = 'A' and stat = 'ucl'), expect=CINV(0.975, 6) / 2 / 3.5 * 100)
%qc_num(data=o, where=%STR(trt = 'B' and stat = 'n'), expect=0)
%qc_num(data=o, where=%STR(trt = 'B' and stat = 'exposure'), expect=2)
%qc_num(data=o, where=%STR(trt = 'B' and stat = 'rate'), expect=0)
%qc_num(data=o, where=%STR(trt = 'B' and stat = 'lcl'), expect=0)
%qc_num(data=o, where=%STR(trt = 'B' and stat = 'ucl'), expect=CINV(0.975, 2) / 2 / 2 * 100)

%qc_report(rate, 10)
