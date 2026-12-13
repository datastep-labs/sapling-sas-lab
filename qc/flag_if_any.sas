/* Sapling SAS lab | Check %flag_if_any | 1.11.0
   Completers, Y or N on every row of a subject

   Start with an empty WORK in a separate SAS session. Load Sapling,
   then run this file from the qc folder. Use only these example data.

   Expected result
   Rows 1 and 3 (S1) Y; row 2 (S2, withdrawn) N; row 4 (S3, no record) N; S5 of qc_a_ds
   adds no row: 4 rows, in their order.
   Basis
   Hand reading.

   Definition   https://github.com/datastep-labs/sapling-sas/blob/main/macros/flag_if_any.sas
   Example      https://github.com/datastep-labs/sapling-sas-lab/blob/main/macro-examples/flag_if_any.sas
*/
%INCLUDE "_checks.sas";
%qc_open(flag_if_any)

/* Disposition records: S1 COMPLETED; S2 WITHDRAWN; S5 (not a subject of the data) COMPLETED */
DATA qc_a_ds;
  LENGTH usubjid $8 dsdecod $20;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ dsdecod $;
DATALINES4;
S1|COMPLETED
S2|WITHDRAWN
S5|COMPLETED
;;;;
RUN;

/* Rows of subjects for %flag_if_any (S1 twice, S3 has no disposition record) */
DATA qc_a_fia;
  LENGTH usubjid $8;
  INFILE DATALINES4 DLM='|' DSD TRUNCOVER;
  INPUT usubjid $ row;
DATALINES4;
S1|1
S2|2
S1|3
S3|4
;;;;
RUN;

/* Run the macro and compare its output with the expected values. */
DATA fia;
  SET qc_a_fia;
RUN;
%flag_if_any(data=fia, from=qc_a_ds, where=(dsdecod = 'COMPLETED'), new=complfl)
%qc_nobs(data=fia, expect=4)
%qc_text(data=fia, where=%STR(row = 1), var=complfl, expect='Y')
%qc_text(data=fia, where=%STR(row = 2), var=complfl, expect='N')
%qc_text(data=fia, where=%STR(row = 3), var=complfl, expect='Y')
%qc_text(data=fia, where=%STR(row = 4), var=complfl, expect='N')

%qc_report(flag_if_any, 5)
