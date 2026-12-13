/* Sapling SAS lab | Check %adam_ae | 1.11.0
   Use inclusive treatment and follow up bounds

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Events 2 and 3 meet the onset rule. Event 4 is outside.
   Basis
   Manual calculation from the synthetic input records.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_ae.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/adam_ae.sas
*/
%INCLUDE "_checks.sas";
%qc_open(adam_ae)

/* Single period reference subject data */
DATA qc_demo_sl;
  LENGTH studyid $8 usubjid $8 trt01p $12 trt01a $12;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT studyid $ usubjid $ trt01p $ trt01a $ trtsdt :YYMMDD10. trtedt :YYMMDD10.;
  FORMAT trtsdt trtedt DATE9.;
DATALINES4;
D|S1|Arm A|Arm B|2024-03-01|2024-03-10
D|S2|Arm B|Arm B|2024-03-01|2024-03-20
D|S3|Arm A|||
;;;;
RUN;

/* Four events around exposure, one incomplete onset and one unexposed subject */
DATA qc_demo_ae;
  LENGTH studyid $8 usubjid $8 aestdtc $25 aeendtc $25;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT studyid $ usubjid $ aeseq aestdtc $ aeendtc $;
DATALINES4;
D|S1|1|2024-02-29|2024-03-02
D|S1|2|2024-03-01|2024-03-01
D|S1|3|2024-03-17|
D|S1|4|2024-03-18|
D|S2|5|2024-03|
D|S3|6|2024-03-15|
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%adam_ae(data=qc_demo_ae, from=qc_demo_sl, days=7, out=o)
%qc_nobs(data=o, where=%STR(trtemfl='Y'), expect=2)
%qc_text(data=o, where=%STR(aeseq=2), var=trtemfl, expect='Y')
%qc_text(data=o, where=%STR(aeseq=3), var=trtemfl, expect='Y')
%qc_text(data=o, where=%STR(aeseq=4), var=trtemfl, expect='N')

%qc_report(adam_ae, 4)
