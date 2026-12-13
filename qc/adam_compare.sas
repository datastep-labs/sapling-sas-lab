/* Sapling SAS lab | Check %adam_compare | 1.11.0
   Identify mismatches and both directions of unmatched records

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Four failures, including VALUE for the numeric difference and TXT for the label.
   Basis
   Manual calculation from the synthetic input records.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_compare.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/adam_compare.sas
*/
%INCLUDE "_checks.sas";
%qc_open(adam_compare)

/* Three rows with a missing numeric value */
DATA qc_demo_left;
  LENGTH txt $12;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT id value txt $;
DATALINES4;
1|10|A
2|20|B
3|.|C
;;;;
RUN;

/* One rounding difference, a new label and an unmatched key */
DATA qc_demo_right;
  LENGTH txt $12;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT id value txt $;
DATALINES4;
1|10.00001|A
2|20|Z
4|.|C
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%adam_compare(data=qc_demo_left, from=qc_demo_right, by=id, vars=value txt, out=o)
%qc_nobs(data=o, where=%STR(qcstatus='FAIL'), expect=4)
%qc_text(data=o, where=%STR(id=1), var=qcvar, expect='VALUE')
%qc_text(data=o, where=%STR(id=2), var=qcvar, expect='TXT')
%qc_text(data=o, where=%STR(id=3), var=qcissue, expect='PRODUCTION_ONLY')
%qc_text(data=o, where=%STR(id=4), var=qcissue, expect='REFERENCE_ONLY')

%qc_report(adam_compare, 5)
