/* Sapling SAS lab | Check %adam_adsl | 1.11.0
   Keep all subjects and distinguish actual from planned treatment

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Three rows, two exposed, S1 assigned Arm A but treated with Arm B.
   Basis
   Manual calculation from the synthetic input records.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/adam_adsl.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/adam_adsl.sas
*/
%INCLUDE "_checks.sas";
%qc_open(adam_adsl)

/* Three assigned subjects, including a treatment change and an unexposed subject */
DATA qc_demo_dm;
  LENGTH studyid $8 usubjid $8 subjid $4 siteid $4 ageu $8 sex $1 race $12 arm $12 actarm $12;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT studyid $ usubjid $ subjid $ siteid $ age ageu $ sex $ race $ arm $ actarm $;
DATALINES4;
D|S1|01|01|35|YEARS|M|ASIAN|Arm A|Arm B
D|S2|02|01|66|YEARS|F|WHITE|Arm B|Arm B
D|S3|03|01|28|YEARS|F|ASIAN|Arm A|
;;;;
RUN;

/* Out of order nested exposure intervals, placebo and zero active dose */
DATA qc_demo_ex;
  LENGTH studyid $8 usubjid $8 extrt $12 exstdtc $20 exendtc $20;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT studyid $ usubjid $ exseq exdose extrt $ exstdtc $ exendtc $;
DATALINES4;
D|S1|2|3|ACTIVE|2024-03-01|2024-03-09
D|S1|1|3|ACTIVE|2024-02-28|2024-03-12
D|S2|1|0|PLACEBO|2024-03-01|2024-03-06
D|S3|1|0|ACTIVE|2024-03-02|2024-03-05
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%adam_adsl(data=qc_demo_dm, from=qc_demo_ex, where=(exdose > 0 OR extrt = 'PLACEBO'), safety=exposed, out=o)
%qc_nobs(data=o, expect=3)
%qc_nobs(data=o, where=%STR(saffl='Y'), expect=2)
%qc_text(data=o, where=%STR(usubjid='S1'), var=trt01p, expect='Arm A')
%qc_text(data=o, where=%STR(usubjid='S1'), var=trt01a, expect='Arm B')

%qc_report(adam_adsl, 4)
