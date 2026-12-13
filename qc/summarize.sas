/* Sapling SAS lab | Check %summarize | 1.11.0
   Sum, mean, maximum and minimum of the records of each subject

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   S1 (10, 5): sum 15, mean 7.5, max 10, min 5; S3 (7): 7 each; S4 (no record): missing.
   Basis
   Hand calculation.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/summarize.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/summarize.sas
*/
%INCLUDE "_checks.sas";
%qc_open(summarize)

/* Subjects for %summarize: S1 S2 S3 S4 */
DATA qc_a_ssl;
  LENGTH usubjid $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $;
DATALINES4;
S1
S2
S3
S4
;;;;
RUN;

/* Records for %summarize: S1 10 and 5; S2 two missing values; S3 7; S4 none */
DATA qc_a_sx;
  LENGTH usubjid $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ days;
DATALINES4;
S1|10
S1|5
S2|
S2|
S3|7
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
DATA s;
  SET qc_a_ssl;
RUN;
%summarize(data=s, from=qc_a_sx, value=days, new=dsum)
%summarize(data=s, from=qc_a_sx, value=days, stat=mean, new=dmean)
%summarize(data=s, from=qc_a_sx, value=days, stat=max, new=dmax)
%summarize(data=s, from=qc_a_sx, value=days, stat=min, new=dmin)
%qc_num(data=s, where=%STR(usubjid = 'S1'), var=dsum, expect=15)
%qc_num(data=s, where=%STR(usubjid = 'S1'), var=dmean, expect=7.5)
%qc_num(data=s, where=%STR(usubjid = 'S1'), var=dmax, expect=10)
%qc_num(data=s, where=%STR(usubjid = 'S1'), var=dmin, expect=5)
%qc_num(data=s, where=%STR(usubjid = 'S3'), var=dmean, expect=7)
%qc_num(data=s, where=%STR(usubjid = 'S4'), var=dsum, expect=.)
%qc_nobs(data=s, expect=4)

%qc_report(summarize, 7)
