/* Sapling SAS lab | Check %pick | 1.11.0
   The first exposure date of each subject

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   firstdt: S1 2025-01-05, S2 2025-02-01, S3 missing (no record); dose1 (the first record
   as the data are): S1 10, S2 40; the rows keep their order (S2 first).
   Basis
   Hand sort.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/pick.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/pick.sas
*/
%INCLUDE "_checks.sas";
%qc_open(pick)

/* Subjects for %pick: S2, S1, S3 (no record in the exposure) */
DATA qc_a_psl;
  LENGTH usubjid $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ trtsdt;
DATALINES4;
S2|0
S1|0
S3|0
;;;;
RUN;

/* Exposure records: S1 2025-01-10 (seq 2, dose 10), 2025-01-05 (seq 1, dose 20), no date (seq 3, dose 30); S2 2025-02-01 (dose 40) */
DATA qc_a_ex;
  LENGTH usubjid $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ exstdt :YYMMDD10. exseq dose;
  FORMAT exstdt DATE9.;
DATALINES4;
S1|2025-01-10|2|10
S1|2025-01-05|1|20
S1||3|30
S2|2025-02-01|1|40
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
DATA sl;
  SET qc_a_psl;
RUN;
%pick(data=sl, from=qc_a_ex, value=exstdt, order=exstdt exseq, which=first, format=DATE9., new=firstdt)
%pick(data=sl, from=qc_a_ex, value=dose, new=dose1)
%qc_num(data=sl, where=%STR(usubjid = 'S1'), var=firstdt, expect='05JAN2025'd)
%qc_num(data=sl, where=%STR(usubjid = 'S2'), var=firstdt, expect='01FEB2025'd)
%qc_num(data=sl, where=%STR(usubjid = 'S3'), var=firstdt, expect=.)
%qc_num(data=sl, where=%STR(usubjid = 'S1'), var=dose1, expect=10)
%qc_num(data=sl, where=%STR(usubjid = 'S2'), var=dose1, expect=40)
DATA _null_;
  SET sl(OBS=1);
  CALL SYMPUTX('row1', usubjid);
RUN;
%qc_value(got=&row1., expect=S2, what=the rows keep their order)

%qc_report(pick, 6)
