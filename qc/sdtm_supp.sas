/* Sapling SAS lab | Check %sdtm_supp | 1.11.0
   Join two qualifiers for one event

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Only event 3 receives both values. Six parents remain.
   Basis
   Manual calculation from the synthetic input records.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/sdtm_supp.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/sdtm_supp.sas
*/
%INCLUDE "_checks.sas";
%qc_open(sdtm_supp)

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

/* Qualifiers at subject and event level */
DATA qc_demo_supp;
  LENGTH studyid $8 usubjid $8 rdomain $2 idvar $8 idvarval $8 qnam $8 qval $30;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT studyid $ usubjid $ rdomain $ idvar $ idvarval $ qnam $ qval $;
DATALINES4;
D|S1|AE|AESEQ|3|GRADE|TWO
D|S1|AE|AESEQ|3|TERM|Dizziness
D|S1|AE|AESEQ|1|GRADE|ONE
D|S1|DM|||RACE2|OTHER
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
%sdtm_supp(data=qc_demo_ae, from=qc_demo_supp, domain=AE, idvar=aeseq, qnam=grade term, out=o)
%qc_nobs(data=o, expect=6)
%qc_text(data=o, where=%STR(aeseq=3), var=grade, expect='TWO')
%qc_text(data=o, where=%STR(aeseq=3), var=term, expect='Dizziness')

%qc_report(sdtm_supp, 3)
