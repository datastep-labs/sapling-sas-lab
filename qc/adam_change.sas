/* Sapling SAS lab | Check %adam_change | 1.11.0
   Select the latest observed baseline, resolving ties by sequence

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   S1 has a single flag on sequence 3 and a baseline of 100 on all six records.
   Basis
   Manual calculation from the synthetic input records.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_change.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/adam_change.sas
*/
%INCLUDE "_checks.sas";
%qc_open(adam_change)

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

/* Run the macro and compare its output with the expected values. */
%adam_change(data=qc_demo_series, where=(NOT MISSING(ady) AND ady < 0), post=(ady > 0), out=o)
%qc_nobs(data=o, where=%STR(usubjid='S1' AND ablfl='Y' AND aseq=3), expect=1)
%qc_nobs(data=o, where=%STR(usubjid='S1' AND base=100), expect=6)
%qc_nobs(data=o, where=%STR(ablfl='Y'), expect=2)

%qc_report(adam_change, 3)
