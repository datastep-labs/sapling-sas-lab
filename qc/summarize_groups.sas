/* Sapling SAS lab | Check %summarize_groups | 1.11.0
   One record per group, a statistic per variable

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   4 records: (S1 W1) s1 max 1, s2 sum 12; (S1 W2) s1 1, s2 missing (only missing); (S2
   no visit) 1, 2; (S2 W1) s1 missing (only missing), s2 3. mean min: (S1 W1) s1 0.5, s2
   5.
   Basis
   Hand calculation.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/summarize_groups.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/summarize_groups.sas
*/
%INCLUDE "_checks.sas";
%qc_open(summarize_groups)

/* Records for %summarize_groups: (S1 W1) s1 1 0, s2 5 7; (S1 W2) s1 1, s2 missing; (S2 W1) s1 missing, s2 3; (S2 no visit) s1 1, s2 2 */
DATA qc_a_sg;
  LENGTH usubjid $8 avisit $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ avisit $ s1 s2;
DATALINES4;
S1|W1|1|5
S1|W1|0|7
S1|W2|1|
S2|W1||3
S2||1|2
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%summarize_groups(data=qc_a_sg, by=usubjid avisit, vars=s1 s2, stats=max sum, out=g)
%qc_nobs(data=g, expect=4)
%qc_num(data=g, where=%STR(usubjid = 'S1' and avisit = 'W1'), var=s1, expect=1)
%qc_num(data=g, where=%STR(usubjid = 'S1' and avisit = 'W1'), var=s2, expect=12)
%qc_num(data=g, where=%STR(usubjid = 'S1' and avisit = 'W2'), var=s2, expect=.)
%qc_num(data=g, where=%STR(usubjid = 'S2' and avisit = 'W1'), var=s1, expect=.)
%qc_num(data=g, where=%STR(usubjid = 'S2' and avisit = 'W1'), var=s2, expect=3)
%summarize_groups(data=qc_a_sg, by=usubjid avisit, vars=s1 s2, stats=mean min, out=g2)
%qc_num(data=g2, where=%STR(usubjid = 'S1' and avisit = 'W1'), var=s1, expect=0.5)
%qc_num(data=g2, where=%STR(usubjid = 'S1' and avisit = 'W1'), var=s2, expect=5)

%qc_report(summarize_groups, 8)
