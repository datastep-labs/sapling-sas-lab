/* Sapling SAS lab | Check %chisq | 1.11.0
   The Pearson chi-square of a 2 x 2 table by hand, a subject with two records

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Subjects once: A 7 Y 3 N, B 2 Y 8 N (S01 counted once). X2 = N(ad - bc)^2 / (r1 r2 c1
   c2) = 20 x (56 - 6)^2 / (10 x 10 x 9 x 11) = 5.050505 on 1 df; p = 0.024619; text
   "0.025".
   Basis
   Hand calculation; the chi-square distribution function (PROBCHI, pchisq).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/chisq.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/chisq.sas
*/
%INCLUDE "_checks.sas";
%qc_open(chisq)

/* Responders by group and visit: V1 A 7 Y 3 N, B 2 Y 8 N (S01 has two records at V1); V2 A 5/5, B 5/5; V3 all Y */
DATA qc_t_chi;
  LENGTH usubjid $8 trt $1 visit $2 resp $1;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ visit $ resp $;
DATALINES4;
S01|A|V1|Y
S01|A|V1|Y
S02|A|V1|Y
S03|A|V1|Y
S04|A|V1|Y
S05|A|V1|Y
S06|A|V1|Y
S07|A|V1|Y
S08|A|V1|N
S09|A|V1|N
S10|A|V1|N
S11|B|V1|Y
S12|B|V1|Y
S13|B|V1|N
S14|B|V1|N
S15|B|V1|N
S16|B|V1|N
S17|B|V1|N
S18|B|V1|N
S19|B|V1|N
S20|B|V1|N
S01|A|V2|Y
S02|A|V2|Y
S03|A|V2|Y
S04|A|V2|Y
S05|A|V2|Y
S06|A|V2|N
S07|A|V2|N
S08|A|V2|N
S09|A|V2|N
S10|A|V2|N
S11|B|V2|Y
S12|B|V2|Y
S13|B|V2|Y
S14|B|V2|Y
S15|B|V2|Y
S16|B|V2|N
S17|B|V2|N
S18|B|V2|N
S19|B|V2|N
S20|B|V2|N
S01|A|V3|Y
S02|A|V3|Y
S11|B|V3|Y
S12|B|V3|Y
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%chisq(data=qc_t_chi, where=(visit = 'V1'), var=resp, by=trt, out=o)
%qc_nobs(data=o, expect=1)
%qc_num(data=o, where=%STR(stat = 'pval'), expect=1 - PROBCHI(50000 / 9900, 1))
%qc_text(data=o, where=%STR(stat = 'pval'), expect='0.025')

%qc_report(chisq, 3)
