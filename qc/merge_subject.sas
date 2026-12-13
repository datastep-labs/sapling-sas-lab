/* Sapling SAS lab | Check %merge_subject | 1.11.0
   The variables of the subject on every row, one under another name

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Row 1 S2: age 60, sex M, TRTP Placebo; rows 2 and 3 S1: age 50, F, Drug A; 5 rows in
   their order (S2 first).
   Basis
   Hand reading.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/merge_subject.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/merge_subject.sas
*/
%INCLUDE "_checks.sas";
%qc_open(merge_subject)

/* Event rows for %merge_subject: S2, S1, S1, S9 (not in the subjects), X-01&Q's */
DATA qc_a_ae;
  LENGTH usubjid $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ aeseq;
DATALINES4;
S2|1
S1|1
S1|2
S9|1
X-01&Q's|1
;;;;
RUN;

/* Subjects for %merge_subject, one row each, one with special characters in USUBJID */
DATA qc_a_msl;
  LENGTH usubjid $8 sex $1 trt01p $40;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ age sex $ trt01p $;
DATALINES4;
S1|50|F|Drug A
S2|60|M|Placebo
S3|70|F|Drug A
X-01&Q's|33|M|Drug A & B (high dose) 50 % <x>
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
DATA ae;
  SET qc_a_ae;
RUN;
%merge_subject(data=ae, from=qc_a_msl, vars=age sex trtp=trt01p)
%qc_nobs(data=ae, expect=5)
%qc_num(data=ae, where=%STR(usubjid = 'S2'), var=age, expect=60)
%qc_text(data=ae, where=%STR(usubjid = 'S2'), var=trtp, expect='Placebo')
%qc_nobs(data=ae, where=%STR(usubjid = 'S1' and age = 50 and sex = 'F' and trtp = 'Drug A'), expect=2)
DATA _null_;
  SET ae(OBS=1);
  CALL SYMPUTX('row1', usubjid);
RUN;
%qc_value(got=&row1., expect=S2, what=the rows keep their order)

%qc_report(merge_subject, 5)
