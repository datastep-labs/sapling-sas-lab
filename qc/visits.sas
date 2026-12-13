/* Sapling SAS lab | Check %visits | 1.11.0
   The analysis visit of each visit; a visit not in the list

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   SCREENING: 0 Baseline; WEEK 2: 2 Week 2; UNSCHEDULED 2.1: AVISITN missing, AVISIT
   blank; WEEK 4 (EOT): 4 "Week 4 & EOT" (with & and parentheses).
   Basis
   Hand reading.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/visits.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/visits.sas
*/
%INCLUDE "_checks.sas";
%qc_open(visits)

/* Records for %visits: SCREENING, WEEK 2, UNSCHEDULED 2.1 (not in the list), WEEK 4 (EOT) */
DATA qc_a_vi;
  LENGTH usubjid $8 visit $40;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ visit $ lbseq;
DATALINES4;
S1|SCREENING|1
S1|WEEK 2|2
S1|UNSCHEDULED 2.1|3
S2|WEEK 4 (EOT)|1
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
DATA vi;
  SET qc_a_vi;
RUN;
%visits(data=vi, visits=%NRSTR("SCREENING" 0 "Baseline" # "WEEK 2" 2 "Week 2" # "WEEK 4 (EOT)" 4 "Week 4 & EOT"))
%qc_num(data=vi, where=%STR(lbseq = 1 and usubjid = 'S1'), var=avisitn, expect=0)
%qc_text(data=vi, where=%STR(lbseq = 1 and usubjid = 'S1'), var=avisit, expect='Baseline')
%qc_num(data=vi, where=%STR(lbseq = 2), var=avisitn, expect=2)
%qc_num(data=vi, where=%STR(lbseq = 3), var=avisitn, expect=.)
%qc_text(data=vi, where=%STR(lbseq = 3), var=avisit, expect='')
%qc_num(data=vi, where=%STR(usubjid = 'S2'), var=avisitn, expect=4)
%qc_text(data=vi, where=%STR(usubjid = 'S2'), var=avisit, expect=%NRSTR('Week 4 & EOT'))

%qc_report(visits, 7)
