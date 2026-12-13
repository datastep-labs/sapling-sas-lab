/* Sapling SAS lab | Check %adjust | 1.11.0
   Bonferroni, Holm and Hochberg of three p-values, by hand

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Bonferroni: 3p: A 0.03, B 0.12, C 0.09. Holm (sorted 0.01 0.03 0.04): A 3 x 0.01 =
   0.03, C max(0.03, 2 x 0.03) = 0.06, B max(0.06, 1 x 0.04) = 0.06. Hochberg (from the
   largest): B 0.04, C min(0.04, 2 x 0.03) = 0.04, A min(0.04, 3 x 0.01) = 0.03. The
   result: the 6 rows of data= and 3 rows padj.
   Basis
   Hand calculation (Holm 1979; Hochberg 1988).

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/adjust.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/adjust.sas
*/
%INCLUDE "_checks.sas";
%qc_open(adjust)

/* A result of pairs: A, B, C against P with p-values 0.01, 0.04, 0.03 and a difference row each */
DATA qc_t_p;
  LENGTH trt $1 versus $1 stat $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT trt $ versus $ stat $ value;
DATALINES4;
A|P|diff|1.5
A|P|pval|0.01
B|P|diff|0.8
B|P|pval|0.04
C|P|diff|1.1
C|P|pval|0.03
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%adjust(data=qc_t_p, by=trt, family="A" "P" # "B" "P" # "C" "P", method=bonferroni, out=b)
%adjust(data=qc_t_p, by=trt, family="A" "P" # "B" "P" # "C" "P", method=holm, out=h)
%adjust(data=qc_t_p, by=trt, family="A" "P" # "B" "P" # "C" "P", method=hochberg, out=g)
%qc_nobs(data=b, expect=9)
%qc_num(data=b, where=%STR(trt = 'A' and stat = 'padj'), expect=0.03)
%qc_num(data=b, where=%STR(trt = 'B' and stat = 'padj'), expect=0.12)
%qc_num(data=b, where=%STR(trt = 'C' and stat = 'padj'), expect=0.09)
%qc_num(data=h, where=%STR(trt = 'A' and stat = 'padj'), expect=0.03)
%qc_num(data=h, where=%STR(trt = 'B' and stat = 'padj'), expect=0.06)
%qc_num(data=h, where=%STR(trt = 'C' and stat = 'padj'), expect=0.06)
%qc_num(data=g, where=%STR(trt = 'A' and stat = 'padj'), expect=0.03)
%qc_num(data=g, where=%STR(trt = 'B' and stat = 'padj'), expect=0.04)
%qc_num(data=g, where=%STR(trt = 'C' and stat = 'padj'), expect=0.04)

%qc_report(adjust, 10)
