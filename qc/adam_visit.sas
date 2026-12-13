/* Sapling SAS lab | Check %adam_visit | 1.11.0
   Choose the later equidistant day and ignore a missing target value

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   S1 selects sequence 5 for Week 1 and sequence 2 for Start.
   Basis
   Manual calculation from the synthetic input records.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_visit.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/adam_visit.sas
*/
%INCLUDE "_checks.sas";
%qc_open(adam_visit)

/* Unsorted series with a tied baseline, missing result, zero baseline and no baseline */
DATA qc_demo_series;
  LENGTH studyid $8 usubjid $8 paramcd $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT studyid $ usubjid $ paramcd $ aseq adt ady aval;
DATALINES4;
D|S1|SBP|5|9|9|108
D|S1|SBP|1|-4|-4|80
D|S1|SBP|2|-1|-1|95
D|S1|SBP|3|-1|-1|100
D|S1|SBP|4|7|7|90
D|S1|SBP|6|8|8|.
D|S2|SBP|1|-1|-1|0
D|S2|SBP|2|8|8|55
D|S3|SBP|1|8|8|91
;;;;
RUN;

/* Unsorted disjoint windows crossing the origin */
DATA qc_demo_win;
  LENGTH avisit $20;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT avisit $ avisitn awlo awhi awtarget;
DATALINES4;
Week 1|1|6|10|8
Start|0|-2|2|1
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%adam_visit(data=qc_demo_series, from=qc_demo_win, where=(NOT MISSING(aval)), tie=later, out=o)
%qc_nobs(data=o, expect=9)
%qc_nobs(data=o, where=%STR(usubjid='S1' AND aseq=5 AND anl01fl='Y'), expect=1)
%qc_nobs(data=o, where=%STR(usubjid='S1' AND aseq=2 AND anl01fl='Y'), expect=1)
%qc_nobs(data=o, where=%STR(anl01fl='Y' AND MISSING(aval)), expect=0)

%qc_report(adam_visit, 4)
