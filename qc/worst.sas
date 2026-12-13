/* Sapling SAS lab | Check %worst | 1.11.0
   The worst grade of each subject, two records at the worst, a missing grade

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   No by=: W1 SEVERE twice (seq 2 and 3), W2 MODERATE (the missing grade is left out), W3
   none (only a missing grade), W4 MODERATE: 4 records. by=term: W1/T1 SEVERE (seq 2),
   W1/T2 SEVERE (seq 3), W2/T1 MODERATE, W4/T1 MILD, W4/T2 MODERATE: 5 records. All
   variables of data= kept (seq, trt).
   Basis
   Hand reading.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/worst.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/worst.sas
*/
%INCLUDE "_checks.sas";
%qc_open(worst)

/* Grades for %worst: W1 MILD, SEVERE, SEVERE (two worst records); W2 MODERATE and a missing grade; W3 only a missing grade; W4 T1 MILD, T2 MODERATE */
DATA qc_wae;
  LENGTH usubjid $8 trt $1 term $8 sev $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trt $ term $ sev $ seq;
DATALINES4;
W1|A|T1|MILD|1
W1|A|T1|SEVERE|2
W1|A|T2|SEVERE|3
W2|A|T1|MODERATE|1
W2|A|T1||2
W3|B|T1||1
W4|B|T1|MILD|1
W4|B|T2|MODERATE|2
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%worst(data=qc_wae, var=sev, levels='MILD' 'MODERATE' 'SEVERE', out=w)
%qc_nobs(data=w, expect=4)
%qc_nobs(data=w, where=%STR(usubjid = 'W1' and sev = 'SEVERE'), expect=2)
%qc_nobs(data=w, where=%STR(usubjid = 'W3'), expect=0)
%qc_text(data=w, where=%STR(usubjid = 'W2'), var=sev, expect='MODERATE')
%qc_num(data=w, where=%STR(usubjid = 'W4'), var=seq, expect=2)
%worst(data=qc_wae, var=sev, by=term, levels='MILD' 'MODERATE' 'SEVERE', out=wt)
%qc_nobs(data=wt, expect=5)
%qc_num(data=wt, where=%STR(usubjid = 'W1' and term = 'T1'), var=seq, expect=2)
%qc_text(data=wt, where=%STR(usubjid = 'W4' and term = 'T1'), var=sev, expect='MILD')
%qc_text(data=wt, where=%STR(usubjid = 'W4' and term = 'T1'), var=trt, expect='B')

%qc_report(worst, 9)
